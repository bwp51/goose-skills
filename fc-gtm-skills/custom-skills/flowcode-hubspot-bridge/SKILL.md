---
name: flowcode-hubspot-bridge
description: >
  Drop-in replacement for the Supabase lead storage layer used across goose-skills.
  Routes all lead read/write operations to HubSpot CRM via its REST API. Provides
  contact dedup, outreach cooldown checks, and lead logging — all through HubSpot
  instead of Supabase. Zero external Python dependencies (urllib only).
tags: [crm, hubspot, integration]
---

# Flowcode HubSpot Bridge

Replaces the Supabase database layer with HubSpot CRM for all lead storage and retrieval operations. When any goose-skill says "upsert to Supabase" or "read from Supabase," use this skill's operations instead.

**Built for:** Flowcode's HubSpot-centered GTM stack. Eliminates the need to set up Supabase while keeping all goose-skills functional.

## When to Auto-Load

Load this skill when:
- Any skill references Supabase for lead storage (intercept and redirect to HubSpot)
- User says "sync to HubSpot", "push leads to CRM", "check if contact exists"
- After `apollo-lead-finder` enrichment completes and leads need to be stored
- Before `cold-email-outreach` needs to pull eligible leads

## Prerequisites

### Environment Variables

```
HUBSPOT_API_KEY=pat-na1-xxxxxxxxxxxxxxxxxxxxx
```

Create a HubSpot Private App with these scopes:
- `crm.objects.contacts.read`
- `crm.objects.contacts.write`
- `crm.objects.companies.read`
- `crm.objects.companies.write`
- `crm.objects.deals.read`
- `crm.objects.deals.write`
- `timeline.events.create` (for outreach logging)

### HubSpot Custom Properties

Ensure these custom properties exist on Contacts (create via HubSpot Settings > Properties if missing):

| Property | Type | Description |
|----------|------|-------------|
| `lead_source` | Single-line text | Set to `goose-skills` for all automated leads |
| `icp_segment` | Single-line text | e.g., `cpg-packaging`, `retail-in-store` |
| `campaign_name` | Single-line text | Campaign that generated this lead |
| `last_outreach_date` | Date | Last date outreach was sent |
| `outreach_count` | Number | Total outreach attempts |
| `qualification_score` | Number | Lead qualification score (0-100) |
| `signal_type` | Single-line text | Signal that triggered outreach |
| `apollo_id` | Single-line text | Apollo person ID for reference |

## Operations

### Operation 1: Search / Dedup Contacts

Replaces `SupabaseClient.get_all_linkedin_urls()` and general lead lookups.

```python
#!/usr/bin/env python3
"""Search HubSpot contacts for dedup before creating new leads."""

import json
import os
import urllib.request
import urllib.parse

HUBSPOT_API_KEY = os.environ["HUBSPOT_API_KEY"]
BASE_URL = "https://api.hubapi.com"

def hubspot_request(method, path, data=None):
    """Make authenticated request to HubSpot API."""
    url = f"{BASE_URL}{path}"
    body = json.dumps(data).encode("utf-8") if data else None
    headers = {
        "Authorization": f"Bearer {HUBSPOT_API_KEY}",
        "Content-Type": "application/json",
    }
    req = urllib.request.Request(url, data=body, headers=headers, method=method)
    with urllib.request.urlopen(req, timeout=30) as resp:
        raw = resp.read().decode("utf-8")
        return json.loads(raw) if raw else None

def search_contacts_by_email(email):
    """Check if a contact exists by email."""
    data = {
        "filterGroups": [{
            "filters": [{
                "propertyName": "email",
                "operator": "EQ",
                "value": email
            }]
        }],
        "properties": ["email", "firstname", "lastname", "company", "linkedin_url", "lead_source"],
        "limit": 1
    }
    result = hubspot_request("POST", "/crm/v3/objects/contacts/search", data)
    return result.get("results", [])

def search_contacts_by_linkedin(linkedin_url):
    """Check if a contact exists by LinkedIn URL."""
    data = {
        "filterGroups": [{
            "filters": [{
                "propertyName": "linkedin_url",
                "operator": "EQ",
                "value": linkedin_url
            }]
        }],
        "properties": ["email", "firstname", "lastname", "company", "linkedin_url"],
        "limit": 1
    }
    result = hubspot_request("POST", "/crm/v3/objects/contacts/search", data)
    return result.get("results", [])

def get_all_linkedin_urls():
    """Fetch all LinkedIn URLs from HubSpot contacts. Replaces SupabaseClient.get_all_linkedin_urls()."""
    all_urls = []
    after = None
    while True:
        params = "?limit=100&properties=linkedin_url"
        if after:
            params += f"&after={after}"
        result = hubspot_request("GET", f"/crm/v3/objects/contacts{params}")
        for contact in result.get("results", []):
            url = contact.get("properties", {}).get("linkedin_url")
            if url:
                all_urls.append(url)
        paging = result.get("paging", {}).get("next")
        if paging:
            after = paging.get("after")
        else:
            break
    return all_urls
```

### Operation 2: Create / Update Contacts

Replaces `SupabaseClient.upsert_leads()`.

```python
def upsert_contact(lead):
    """Create or update a HubSpot contact. Dedup by email first."""
    existing = search_contacts_by_email(lead.get("email", ""))
    properties = {
        "email": lead.get("email"),
        "firstname": lead.get("first_name"),
        "lastname": lead.get("last_name"),
        "company": lead.get("organization_name", lead.get("company")),
        "jobtitle": lead.get("title"),
        "phone": lead.get("phone"),
        "city": lead.get("city"),
        "state": lead.get("state"),
        "country": lead.get("country"),
        "linkedin_url": lead.get("linkedin_url"),
        "lead_source": "goose-skills",
        "icp_segment": lead.get("icp_segment", ""),
        "campaign_name": lead.get("campaign_name", ""),
        "apollo_id": lead.get("apollo_id", ""),
    }
    # Remove None values
    properties = {k: v for k, v in properties.items() if v is not None}

    if existing:
        contact_id = existing[0]["id"]
        hubspot_request("PATCH", f"/crm/v3/objects/contacts/{contact_id}", {"properties": properties})
        return {"action": "updated", "id": contact_id}
    else:
        result = hubspot_request("POST", "/crm/v3/objects/contacts", {"properties": properties})
        return {"action": "created", "id": result["id"]}

def upsert_leads(leads):
    """Batch upsert leads to HubSpot. Replaces SupabaseClient.upsert_leads()."""
    results = {"created": 0, "updated": 0, "errors": 0}
    for lead in leads:
        try:
            result = upsert_contact(lead)
            results[result["action"]] += 1
        except Exception as e:
            print(f"  Error upserting {lead.get('email', 'unknown')}: {e}")
            results["errors"] += 1
    return results
```

### Operation 3: Outreach Cooldown Check

Replaces `check_cooldown()` pattern used in cold-email-outreach.

```python
from datetime import datetime, timedelta

def check_outreach_cooldown(email, cooldown_days=84):
    """Check if a contact is within the outreach cooldown window."""
    existing = search_contacts_by_email(email)
    if not existing:
        return False  # No existing contact = no cooldown
    props = existing[0].get("properties", {})
    last_outreach = props.get("last_outreach_date")
    if not last_outreach:
        return False  # Never contacted = no cooldown
    last_date = datetime.fromisoformat(last_outreach.replace("Z", "+00:00"))
    return (datetime.now(last_date.tzinfo) - last_date).days < cooldown_days

def get_eligible_leads(icp_segment=None, min_score=None, cooldown_days=84):
    """Get leads eligible for outreach (not in cooldown, matching filters)."""
    filters = []
    if icp_segment:
        filters.append({"propertyName": "icp_segment", "operator": "EQ", "value": icp_segment})
    if min_score is not None:
        filters.append({"propertyName": "qualification_score", "operator": "GTE", "value": str(min_score)})

    data = {
        "filterGroups": [{"filters": filters}] if filters else [],
        "properties": [
            "email", "firstname", "lastname", "company", "jobtitle",
            "linkedin_url", "icp_segment", "last_outreach_date",
            "qualification_score", "lead_source"
        ],
        "limit": 100
    }
    result = hubspot_request("POST", "/crm/v3/objects/contacts/search", data)
    contacts = result.get("results", [])

    # Filter out contacts in cooldown
    eligible = []
    for contact in contacts:
        props = contact.get("properties", {})
        if not check_outreach_cooldown(props.get("email", ""), cooldown_days):
            eligible.append(props)
    return eligible
```

### Operation 4: Log Outreach

Replaces Supabase `outreach_log` table writes.

```python
def log_outreach(email, campaign_name, sequence_step, subject):
    """Log an outreach event to HubSpot. Updates contact properties and creates a note."""
    existing = search_contacts_by_email(email)
    if not existing:
        print(f"  Warning: Contact {email} not found in HubSpot for outreach logging")
        return

    contact_id = existing[0]["id"]
    today = datetime.now().strftime("%Y-%m-%d")

    # Update contact outreach properties
    current_count = int(existing[0].get("properties", {}).get("outreach_count") or 0)
    hubspot_request("PATCH", f"/crm/v3/objects/contacts/{contact_id}", {
        "properties": {
            "last_outreach_date": today,
            "outreach_count": str(current_count + 1),
        }
    })

    # Create a note with outreach details
    note_body = f"Outreach: {campaign_name} | Step {sequence_step} | Subject: {subject} | Date: {today}"
    hubspot_request("POST", "/crm/v3/objects/notes", {
        "properties": {"hs_note_body": note_body, "hs_timestamp": datetime.now().isoformat()},
        "associations": [{
            "to": {"id": contact_id},
            "types": [{"associationCategory": "HUBSPOT_DEFINED", "associationTypeId": 202}]
        }]
    })
```

### Operation 5: Create Company

For company-level records from Apollo enrichment.

```python
def upsert_company(company_data):
    """Create or update a HubSpot company. Dedup by domain."""
    domain = company_data.get("domain", "")
    if domain:
        search = hubspot_request("POST", "/crm/v3/objects/companies/search", {
            "filterGroups": [{"filters": [{"propertyName": "domain", "operator": "EQ", "value": domain}]}],
            "limit": 1
        })
        existing = search.get("results", [])
    else:
        existing = []

    properties = {
        "name": company_data.get("name"),
        "domain": domain,
        "industry": company_data.get("industry"),
        "numberofemployees": company_data.get("employee_count"),
        "city": company_data.get("city"),
        "state": company_data.get("state"),
        "country": company_data.get("country"),
        "description": company_data.get("description"),
    }
    properties = {k: v for k, v in properties.items() if v is not None}

    if existing:
        company_id = existing[0]["id"]
        hubspot_request("PATCH", f"/crm/v3/objects/companies/{company_id}", {"properties": properties})
        return {"action": "updated", "id": company_id}
    else:
        result = hubspot_request("POST", "/crm/v3/objects/companies", {"properties": properties})
        return {"action": "created", "id": result["id"]}
```

## Usage Pattern

When any goose-skill references Supabase operations, substitute with:

| Supabase Call | HubSpot Bridge Call |
|---------------|---------------------|
| `client.get_all_linkedin_urls()` | `get_all_linkedin_urls()` |
| `client.upsert_leads(leads)` | `upsert_leads(leads)` |
| `client.count_leads(filters)` | Use `search_contacts_*` with count |
| Read from `outreach_log` | `check_outreach_cooldown(email)` |
| Write to `outreach_log` | `log_outreach(email, campaign, step, subject)` |
| Read `people` table | `get_eligible_leads(icp_segment, min_score)` |

## Field Mapping: goose-skills → HubSpot

| goose-skills field | HubSpot property |
|--------------------|------------------|
| `first_name` | `firstname` |
| `last_name` | `lastname` |
| `email` | `email` |
| `title` | `jobtitle` |
| `organization_name` | `company` |
| `linkedin_url` | `linkedin_url` |
| `phone` | `phone` |
| `city` | `city` |
| `state` | `state` |
| `country` | `country` |
| `client_name` | `lead_source` (set to "goose-skills") |
| `icp_segment` | `icp_segment` (custom) |
| `qualification_score` | `qualification_score` (custom) |

## CSV Fallback

If the HubSpot API is unavailable or for bulk operations exceeding API rate limits (100 requests per 10 seconds), fall back to CSV export:

1. Write leads to `output/flowcode-hubspot-import-{timestamp}.csv`
2. Format columns to match HubSpot's CSV import requirements
3. User imports via HubSpot > Contacts > Import > CSV
4. Mark `lead_source` column as "goose-skills" for tracking

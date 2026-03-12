---
name: flowcode-scan-intent
description: >
  Flowcode-specific buying signal skill. Identifies companies showing QR code
  adoption intent through scan data, job postings, competitor usage, and social
  signals. Scores signals and feeds qualified leads into the outbound pipeline.
  Unique to Flowcode — no generic GTM tool has this signal.
tags: [signals, flowcode, qr-intent]
---

# Flowcode Scan Intent Signal

Identifies companies demonstrating buying intent for an enterprise QR platform by detecting QR-related signals across multiple sources. This is Flowcode's unique competitive moat in prospecting — no other GTM tool can detect these signals.

**Built for:** Flowcode's SDR and marketing teams. Surfaces high-intent companies that are already investing in QR/offline-to-online strategies, making them ideal Flowcode prospects.

## When to Use

- "Find companies that are using QR codes"
- "Who's hiring for QR-related roles?"
- "Find upgrade candidates from our free tier"
- "Which companies are investing in offline-to-online?"
- "Build a signal-based prospecting list"

## Signal Sources & Priority Scoring

### P0 — Highest Intent (Already in Product or Actively Hiring)

**Source A: Free Tier Upgrade Candidates**
- Flowcode free-tier users with high scan volumes (>1,000 scans/month)
- Companies with multiple free-tier accounts (departmental usage)
- Free users hitting feature limits (analytics, dynamic QR, custom domains)
- **Data source:** Internal Flowcode product data (export or API)
- **Outreach angle:** "You're already seeing results — here's what enterprise analytics would show you"

**Source B: Job Posting Intent**
- Companies posting roles mentioning: "QR code", "connected packaging", "offline to online", "customer engagement QR", "scan analytics", "dynamic QR"
- Cross-reference with titles: "Digital Marketing Manager", "Packaging Innovation", "Customer Experience"
- **Data source:** `job-posting-intent` skill (requires Apify) or manual LinkedIn job search
- **Outreach angle:** "I noticed you're building a team around [QR/connected packaging] — here's how Fortune 500 brands are solving this"

### P1 — High Intent (Active QR Usage or Competitor Customers)

**Source C: Competitor Customer Signals**
- Companies visibly using Uniqode, QR Tiger, Bitly QR, or other QR tools
- Identified via: case study mentions on competitor sites, G2/Capterra reviews, LinkedIn posts mentioning competitor tools
- **Data source:** `competitor-post-engagers` skill, `review-scraper` skill, web research
- **Outreach angle:** "Companies like {peer_company} switched to Flowcode for [enterprise analytics / design quality / scale] — here's what changed"

**Source D: QR in Packaging/Marketing**
- Companies with QR codes visible on their product packaging, print ads, or in-store displays
- Identified via: web research, ad creative databases, retail audits, press releases mentioning QR
- **Data source:** Web search: "{company}" "QR code" site:linkedin.com OR site:prnewswire.com
- **Outreach angle:** "I saw your QR campaign on [product/ad] — here's how to 10x the data you're capturing from those scans"

### P2 — Medium Intent (Strategic Interest)

**Source E: LinkedIn/Social Signals**
- Company leaders posting about: offline-to-online strategy, first-party data, connected experiences, phygital, retail innovation
- Company engaging with QR/offline-to-online content
- **Data source:** `linkedin-post-research` skill, manual LinkedIn search
- **Outreach angle:** "Your post about [topic] resonated — here's how {peer_company} turned that strategy into [metric]"

**Source F: Industry Event Signals**
- Companies presenting at or attending events focused on: retail innovation, connected packaging, martech, customer engagement
- **Data source:** Web search for event speaker lists, attendee directories
- **Outreach angle:** "I saw your team at [event] — here's a case study from [vertical] that maps to what you shared about [topic]"

## Execution Workflow

### Phase 1: Signal Collection

```
Step 1: Define target verticals (use flowcode-icp-*.json configs)
Step 2: Run signal scans per source:
  - P0-A: Export Flowcode free-tier high-volume users (internal data)
  - P0-B: Search job postings for QR-related keywords
  - P1-C: Scrape competitor case studies and G2 reviews
  - P1-D: Web search for QR in packaging/ads per vertical
  - P2-E: LinkedIn keyword monitoring
  - P2-F: Event attendee research
Step 3: Deduplicate across sources (same company may appear in multiple signals)
Step 4: Score and rank by signal priority (P0 > P1 > P2)
```

### Phase 2: Lead Identification

```
Step 5: For each signal company, use apollo-lead-finder to find decision-makers:
  - Match titles from the relevant ICP config (CPG, Retail, Sports/Media, Enterprise)
  - Prioritize VP/Director of Marketing, Digital, Innovation, CX
Step 6: Enrich contacts via Apollo (paid credits)
Step 7: Dedup against HubSpot via flowcode-hubspot-bridge
Step 8: Check outreach cooldown (84-day window)
```

### Phase 3: Outreach Preparation

```
Step 9: Generate personalized email hooks per signal type:
  - Reference the specific signal (their job posting, their QR campaign, their LinkedIn post)
  - Include vertical-specific proof points from flowcode-brand.json
  - Use Flowcode brand voice from brand-voice config
Step 10: Route to cold-email-outreach or manual outreach queue
Step 11: Log to HubSpot via flowcode-hubspot-bridge with signal metadata
```

## Output Format

For each qualified signal, produce:

```
Company: {company_name}
Domain: {domain}
Signal Type: {P0-A | P0-B | P1-C | P1-D | P2-E | P2-F}
Signal Detail: {specific evidence — job posting URL, QR campaign screenshot, LinkedIn post}
Signal Date: {when detected}
Vertical: {CPG | Retail | Sports/Media | Enterprise | Other}
Decision Maker(s):
  - {name} | {title} | {email} | {linkedin_url}
Outreach Angle: {personalized hook based on signal}
Recommended Template: {vertical-outreach template reference}
```

## Integration with Other Skills

| Skill | Integration |
|-------|------------|
| `apollo-lead-finder` | Find decision-makers at signal companies |
| `flowcode-hubspot-bridge` | Store signals and leads in HubSpot |
| `flowcode-vertical-outreach` | Route to vertical-specific email templates |
| `cold-email-outreach` | Launch campaigns for qualified signals |
| `job-posting-intent` | Source for P0-B signals (requires Apify) |
| `competitor-post-engagers` | Source for P1-C signals (requires Apify) |
| `linkedin-post-research` | Source for P2-E signals |
| `signal-detection-pipeline` | Register as additional signal source |
| `contact-cache` | Dedup tracking |

## Search Keywords for Signal Detection

Use these keywords when searching job postings, LinkedIn, and web:

**Primary (QR-specific):**
- "QR code", "dynamic QR", "QR analytics", "scan data", "QR campaign"
- "connected packaging", "smart packaging", "interactive packaging"

**Secondary (strategy-level):**
- "offline to online", "offline-to-online", "O2O strategy"
- "first-party data collection", "cookieless engagement"
- "phygital", "physical-digital bridge"
- "connected experiences", "interactive print"

**Vertical-specific:**
- CPG: "product packaging engagement", "shelf talker", "connected label"
- Retail: "in-store digital", "retail innovation QR", "fitting room technology"
- Sports: "fan engagement QR", "in-venue experience", "stadium technology"
- Media: "second screen", "print to digital", "TV QR code"

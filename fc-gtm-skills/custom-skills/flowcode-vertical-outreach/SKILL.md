---
name: flowcode-vertical-outreach
description: >
  Vertical-specific outreach composite for Flowcode. Chains ICP identification,
  Apollo lead finding, qualification, and email drafting with pre-built templates
  and proof points tailored to CPG, Retail, Sports/Media, Healthcare, Financial
  Services, and Enterprise verticals. Uses Flowcode brand voice throughout.
tags: [outreach, flowcode, vertical]
---

# Flowcode Vertical Outreach

End-to-end outreach engine with vertical-specific messaging for Flowcode's target markets. Each vertical has its own ICP config, email angles, proof points, and case study references. This skill chains multiple goose-skills together with Flowcode-specific context.

**Built for:** Flowcode SDRs running vertical-specific campaigns. Eliminates generic "spray and pray" outreach by leading with industry-specific QR use cases and social proof.

## When to Use

- "Run a CPG outreach campaign"
- "Find retail leads and draft emails"
- "Build a sports & media prospecting list"
- "Launch a vertical campaign for [industry]"
- "I need outreach emails for packaging brands"

## Prerequisites

- Apollo API key configured (`.env`)
- Flowcode ICP configs in `fc-gtm-skills/configs/flowcode-icp-*.json`
- Brand voice config in `fc-gtm-skills/configs/flowcode-brand.json`
- `email-drafting` skill installed
- `apollo-lead-finder` skill installed
- `lead-qualification` skill installed

## Workflow

### Phase 0: Vertical Selection

Ask: **Which vertical are you targeting?**

| Vertical | Config File | Primary Angle |
|----------|-------------|---------------|
| CPG / Packaging | `flowcode-icp-cpg.json` | Packaging as a data channel |
| Retail / In-Store | `flowcode-icp-retail.json` | Every touchpoint is scannable |
| Sports & Media | `flowcode-icp-sports-media.json` | Fan engagement at scale |
| Healthcare | `flowcode-icp-enterprise.json` | Patient engagement + compliance |
| Financial Services | `flowcode-icp-enterprise.json` | Customer engagement + security |
| Enterprise (General) | `flowcode-icp-enterprise.json` | Digital transformation via QR |

### Phase 1: Lead Generation

1. Load the selected ICP config from `fc-gtm-skills/configs/`
2. Run `apollo-lead-finder` with that config
3. Dedup against existing contacts (via `contact-cache` or `flowcode-hubspot-bridge`)
4. Run `lead-qualification` to score and prioritize results

### Phase 2: Email Sequence Generation

Use `email-drafting` skill with the following vertical-specific context injected.

#### CPG / Packaging Vertical

**Subject line angles:**
- "Your packaging is a data channel"
- "{company} + first-party data from every product scan"
- "How {peer_company} captures 50K customer profiles from packaging"

**Email 1 — The Hook (Pain + Peer Proof):**
```
Hi {first_name},

{peer_company} captures 50,000+ customer profiles every month — from their product packaging alone. No app downloads, no loyalty program signups. Just a QR scan.

The brands winning in CPG right now are treating every package as a first-party data touchpoint. With cookies going away, this is the only scalable way to build a direct relationship with the person holding your product.

Flowcode powers this for 70% of the Fortune 500. I'd love to show you what {company}'s packaging data could look like.

Worth 15 minutes this week?
```

**Email 2 — The Proof Point:**
```
{first_name}, quick follow-up —

One of our CPG clients saw a 63% scan-to-engagement conversion rate on their product packaging. That's not a typo — 63%.

The difference? Enterprise QR design that people actually want to scan, plus analytics that show you exactly who's engaging and where.

Happy to share the case study if useful.
```

**Email 3 — The Breakup:**
```
{first_name}, I'll keep this short.

If turning every product package into a measurable customer touchpoint isn't a priority right now, no worries.

But if you're evaluating connected packaging for {company}, I'd rather you see what the Fortune 500 are doing before committing to a tool that can't scale.

Either way — wish you well.
```

#### Retail / In-Store Vertical

**Subject line angles:**
- "Every shelf tag is an untapped engagement surface"
- "How {peer_company} drives in-store digital engagement"
- "{company} + offline-to-online attribution"

**Email 1 — The Hook:**
```
Hi {first_name},

Every shelf tag, receipt, fitting room mirror, and window display in your stores is an engagement surface you're not capturing data from.

{peer_company} uses Flowcode to turn these physical touchpoints into measurable digital interactions — without an app, without friction. Customers scan, engage, and you own the first-party data.

We do this for 70% of the Fortune 500. Would love to show you what it looks like for {company}'s retail footprint.

15 minutes this week?
```

**Email 2 — The Proof Point:**
```
{first_name}, one data point —

Retailers using Flowcode see an average 4x increase in in-store digital engagement compared to traditional signage. The secret is enterprise-grade QR that actually gets scanned (design matters more than you'd think).

We also provide real-time scan analytics by location, time, and device — so you know exactly which stores and placements are driving engagement.

Happy to walk you through a retail-specific demo.
```

#### Sports & Media Vertical

**Subject line angles:**
- "200K+ fan interactions per game"
- "How {peer_company} monetizes in-venue engagement"
- "{company} + real-time fan data"

**Email 1 — The Hook:**
```
Hi {first_name},

{peer_company} drives 200,000+ fan interactions per game using QR codes on jumbotrons, concession stands, seat backs, and printed programs.

Each scan captures first-party fan data — no app required. They know which fans engage, where they engage, and what converts. That data makes their sponsorship packages 3x more valuable.

Flowcode powers this for the biggest names in sports and media. I'd love to show you what {company}'s fan engagement data could look like.

Worth a quick call?
```

**Email 2 — The Proof Point:**
```
{first_name}, quick stat —

In-venue QR engagement rates are 8x higher than digital ads. Fans are already in the moment — they just need a frictionless way to interact.

Our clients use this for everything from exclusive content drops to sponsor activations to real-time polls. Each scan builds a first-party fan profile that makes every sponsorship deal more measurable.

Want to see how this maps to {company}'s venue/media strategy?
```

#### Healthcare Vertical

**Email 1 — The Hook:**
```
Hi {first_name},

Patient engagement starts before the waiting room — and it shouldn't require an app download.

Leading healthcare organizations use Flowcode to connect patients to intake forms, educational content, appointment scheduling, and prescription information through a simple QR scan. HIPAA-compliant, enterprise-grade, zero friction.

I'd love to show you how this works for organizations like {company}.
```

#### Financial Services Vertical

**Email 1 — The Hook:**
```
Hi {first_name},

Every branch poster, statement insert, and ATM screen is a customer engagement opportunity you're probably not measuring.

Financial services firms using Flowcode turn these physical touchpoints into trackable digital interactions — with enterprise security and compliance built in. No app downloads, no friction, full attribution.

Worth 15 minutes to see how this could work for {company}?
```

### Phase 3: Campaign Assembly

1. Generate the full 3-email sequence using the vertical-specific templates above as a starting framework
2. Personalize each email using data from Apollo enrichment (company size, recent news, tech stack)
3. Export in the appropriate format:
   - **Instantly / Smartlead:** Tool-specific CSV via `cold-email-outreach`
   - **HubSpot sequences:** Via `flowcode-hubspot-bridge`
   - **Manual:** Generic CSV with email copy per touch

### Phase 4: Logging & Tracking

1. Log all outreach to HubSpot via `flowcode-hubspot-bridge`
2. Tag contacts with `icp_segment` matching the vertical
3. Set `campaign_name` to `flowcode-{vertical}-{date}`
4. Update `contact-cache` for dedup tracking

## Proof Points by Vertical

Reference these in email personalization:

| Vertical | Proof Point | Metric |
|----------|------------|--------|
| CPG | Packaging scan conversion | 63% engagement rate |
| CPG | Monthly profile captures | 50K+ per brand |
| Retail | In-store engagement lift | 4x vs traditional signage |
| Retail | Location-level analytics | Real-time by store |
| Sports | Per-game fan interactions | 200K+ |
| Sports | Engagement vs digital ads | 8x higher |
| Cross-vertical | Fortune 500 penetration | 70% |
| Cross-vertical | Total scans processed | Billions |

## Competitive Displacement Variant

When targeting known competitor customers (from `flowcode-scan-intent` P1-C signals), modify the email angle:

**Subject:** "Switching from {competitor} to enterprise QR"

**Hook:** "I noticed {company} is using {competitor} for QR — a lot of our enterprise clients started there too. The three things that typically drive the switch: [1] analytics depth, [2] design quality at scale, [3] enterprise SLAs and support. Happy to share what {peer_company} found when they made the move."

Reference battlecards in `fc-gtm-skills/battlecards/vs-{competitor-slug}.md` for objection handling.

---
name: meta-creative-fatigue
description: Grades Meta ads as scale, healthy, fatiguing, dead or still testing using Datadrew's creative intelligence (paid plan), with a sufficiency floor so thin-data ads are never ranked, and turns the result into kill / scale / iterate lists and 1 to 3 creative briefs. Use when someone asks "which creatives are fatiguing", "what should I kill or scale", "why did this ad stop working", or "what should I brief next". Not for account-level tracking and structure (use meta-account-audit).
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#install-in-2-minutes).
> Needs a Datadrew account with Meta Ads connected. **Plan: Paid (AI Intelligence or above)** for the fatigue, performance verdicts, concepts and labels. The free fallback is in "Works without".

# Meta creative fatigue

## Step 0: set up the data through the Datadrew MCP

Run this before the method, every time. Never guess what is connected.

1. **Check the connection.** Call `datadrew_setup_status`. If the Datadrew tools are missing, give the install lines at the top of this file and stop.
2. **Pick the store.** One store: use it. Several: ask which one, then pass the same `shop_id` on every call and check `_active_shop` in each result.
3. **Check the platforms this skill needs.** Required: Meta Ads (`facebook-marketing`). Optional (the answer gets better, the skill still runs): Shopify (`shopify`).
   - Not connected? Say which question needs it in one line, then call `datadrew_setup_link(step="connect_platform", platform=<source_type>, shop_id=...)` and show the link exactly as returned. No store at all: `datadrew_setup_link(step="connect_store")`.
   - Wait for "done", then call `datadrew_setup_status` again. Never say a step worked until the status shows it.
   - `ready: false` means the first sync is still running: Shopify and ad numbers work now, Datadrew analyses (cohorts, creative intelligence) fill in after.
   - Never ask for API keys, passwords or card details in chat. They go on the page the link opens.
   - A required platform the merchant won't connect: switch to "Works without Datadrew" below.
4. **Load Datadrew's playbook** before querying: `datadrew_load_skill("meta-creative-review")`. Follow its caveats. Load `shopifyql-reference` before writing a ShopifyQL query you haven't used before.
5. **Plan.** This skill uses Datadrew analyses that need the AI Intelligence plan. If a tool comes back with an upgrade message, quote `shops[].prices.ai_intelligence` from `datadrew_setup_status`, and only if the merchant wants it call `datadrew_setup_link(step="checkout", shop_id=...)`. Otherwise use the fallback in this file.
6. **Accounts.** Several Meta or Google accounts on one store: list them (`fb_ads_list_ad_accounts`, `google_ads_list_accounts`) and confirm which one. A Google account marked `queryable: false` (closed or no access) can't be read: say so and run without it.

## When to use

- Weekly creative review.
- Mid-sale, to catch a winner that is tiring.
- Before briefing a designer or UGC creator.

Datadrew's built-in `meta-creative-review` playbook is the full method; ask the assistant to load it.

## Data needed

| Data | Through Datadrew |
|---|---|
| Graded ad leaderboard (status, evidence, spend, ROAS) | `fb_ads_get_creative_performance` |
| Frequency and fatigue order | `fb_ads_get_creative_fatigue` |
| Concepts (distinct ideas) and their ROAS | `fb_ads_get_creative_concepts` |
| What the ad says (transcript, first 2 seconds, offer) | `fb_ads_get_creative_labels` |
| Opening lines with hook rate | `fb_ads_get_creative_openings` |
| The image or video itself | `fb_ads_get_creative_media` |

## Method

1. **Window:** last 30 days. Attribution follows the account's unified setting; say so.
2. **Sufficiency floor.** An ad or concept is gradable only with **≥ 15 purchases and ≥ 5 delivery days**. Everything else is "testing: wait", reported with its actual purchases and days. One exception: an ad that converted nothing while spending ≥ 3× the account's median cost per purchase is judged, usually as kill.
3. **Verdicts** (use the tool's status as returned):
   - `scaling` → **Scale**
   - `healthy` → keep
   - `fatiguing` → **Iterate** (proven idea, tired execution)
   - `dead` → **Kill** (fatiguing and ROAS collapsed)
   - `testing` → **Wait**
4. **Fatigue evidence** for each fatiguing or dead ad: CTR vs its own peak, frequency, days live. Frequency comes from the fatigue read, never from summing daily rows.
5. **Concept count.** Report "N ads, M concepts". If the concept read is unavailable, say so; never count ad names as concepts.
6. **Why winners win.** Labels on the top 2 to 3: opening, offer, claim, transcript line.
7. **Openings.** An opening line is "proven" only behind ≥ 1,000 impressions.
8. **Briefs.** 1 to 3: one iteration of a fatiguing winner (keep the concept, change the execution), one new concept. Each cites the evidence.

## Output format

```
Account · Window · Currency · Attribution · "N ads, M concepts" · Labelled spend share

SCALE   | Ad | Concept | Spend | Purchases | ROAS | Evidence |
ITERATE | ...
KILL    | ...
WAIT (testing) | Ad | Spend | Purchases | Days live |

Why the winners win: 2–3 bullets quoting the labels.
Briefs: 1–3, each with Concept · Hook · Format · Evidence.
Media links for anything to act on (links expire in about a day).
```

## Guardrails

- **ROAS here is Meta-reported**, not Shopify revenue.
- **Never rank below the floor.** Most "winners" on thin data are noise.
- **A brief never copies a rival's words.**
- **No per-ad LTV or CAC.** There's no ad-to-order join. Ad-level verdicts use Meta's own purchase reporting.
- **Read-only.** Recommendations; the merchant changes ads in Ads Manager.

## Works without Datadrew

Partly, and on the free plan through raw reads: pull ad-level daily insights (spend, impressions, frequency, CTR, purchases) with `fb_ads_run_insights`, or export them from Ads Manager. Apply the same floor. Flag an ad as fatiguing when its 7-day CTR is ≥ 30% below its own best 7-day CTR and frequency ≥ 3. No concepts, labels or transcripts in this mode.

---
Drew, Datadrew's AI ads agent, runs on the same data. [app.datadrew.io](https://app.datadrew.io)

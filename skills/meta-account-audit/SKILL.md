---
name: meta-account-audit
description: Evidence-ranked audit of a Meta (Facebook and Instagram) ad account for a Shopify store, checking tracking first, then performance against the account's own 90-day baseline, wasted objectives, breakdowns and structure, and cross-checking Meta's purchases against Shopify orders. Use when someone asks "audit my Meta ads", "where am I wasting Meta spend", "what's wrong with my Facebook ads", or "Meta ads health check". Not for one day's sudden move (use meta-what-changed) or per-creative kill/scale calls (use meta-creative-fatigue).
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#install-in-2-minutes).
> Needs a free Datadrew account with Shopify and Meta Ads connected. **Plan: Free.**

# Meta account audit

## Step 0: set up the data through the Datadrew MCP

Run this before the method, every time. Never guess what is connected.

1. **Check the connection.** Call `datadrew_setup_status`. If the Datadrew tools are missing, give the install lines at the top of this file and stop.
2. **Pick the store.** One store: use it. Several: ask which one, then pass the same `shop_id` on every call and check `_active_shop` in each result.
3. **Check the platforms this skill needs.** Required: Meta Ads (`facebook-marketing`), Shopify (`shopify`).
   - Not connected? Say which question needs it in one line, then call `datadrew_setup_link(step="connect_platform", platform=<source_type>, shop_id=...)` and show the link exactly as returned. No store at all: `datadrew_setup_link(step="connect_store")`.
   - Wait for "done", then call `datadrew_setup_status` again. Never say a step worked until the status shows it.
   - `ready: false` means the first sync is still running: Shopify and ad numbers work now, Datadrew analyses (cohorts, creative intelligence) fill in after.
   - Never ask for API keys, passwords or card details in chat. They go on the page the link opens.
   - A required platform the merchant won't connect: switch to "Works without Datadrew" below.
4. **Load Datadrew's playbook** before querying: `datadrew_load_skill("meta-ads-audit")`. Follow its caveats. Load `shopifyql-reference` before writing a ShopifyQL query you haven't used before.
5. **Plan.** Free. Reading the merchant's own connected platforms costs nothing; don't push an upgrade.
6. **Accounts.** Several Meta or Google accounts on one store: list them (`fb_ads_list_ad_accounts`, `google_ads_list_accounts`) and confirm which one. A Google account marked `queryable: false` (closed or no access) can't be read: say so and run without it.

## When to use

- New client or new media buyer.
- ROAS dropped and nobody knows why.
- Quarterly hygiene.

Datadrew's built-in `meta-ads-audit` playbook is the full method. Ask the assistant to load it; the steps below are the summary plus the Shopify cross-check that an ads-only connector can't run.

## Data needed

| Data | Source | Through Datadrew |
|---|---|---|
| Account status, currency, timezone | Meta | `fb_ads_graph_read` |
| Pixels, last fire time, per-event counts | Meta | `fb_ads_get_pixels`, `fb_ads_get_pixel_stats` |
| Account, campaign and breakdown insights | Meta | `fb_ads_run_insights` |
| Campaign and ad set structure, including paused | Meta | `fb_ads_graph_read` |
| Custom audiences | Meta | `fb_ads_list_custom_audiences` |
| Daily orders and net sales | Shopify | `shopify_run_shopifyql` |

## Method

1. **Account state.** If the account isn't active, that is finding #1.
2. **Tracking first.** No pixel, or last fire > 24 hours ago on a spending account = **Critical**. Purchase event at zero recent fires while spend continues = **Critical**. If tracking can't be confirmed, say every conversion metric below may be unreliable.
3. **Shopify cross-check.** Daily Meta-reported purchases vs daily Shopify orders for the last 30 days. Meta purchases > Shopify orders on any day = double-counting or a broken event. Meta purchases < 5% of Shopify orders on a meaningful budget = likely under-tracking. (Never present Meta's number as "true"; this is a sanity check, not attribution.)
4. **Baseline.** Last 30 days vs the 90-day weekly band of the same account. "High" or "low" only ever means against this band.
5. **Campaign table**, top 50 by spend: spend, purchases (use the purchases field; never sum overlapping action types), CPA, purchase ROAS, CTR, CPM, status.
6. **Objective waste.** Spend by campaign objective with purchases. Any non-sales objective (engagement, profile visits, boosted posts) with zero purchases gets listed with its spend share and the line "needs a written reason".
7. **Breakdowns**, one call each: age, gender, country or region, device, placement (publisher platform + position). Flag any segment whose spend share is ≥ 1.5× its purchase share.
8. **Structure.** Flag: > 60% of spend in one campaign, ad sets with < 15 purchases in 30 days splitting the same audience, recently paused ex-winners, the same seed audience in several ad sets.
9. **Rank findings:** priority = severity × spend share. Critical: tracking break, disabled account, zero conversions with spend. High: ROAS < 1 on ≥ 5% of spend, CPM above the account's 90-day band, frequency rising while CTR falls. Medium: segment misallocation, stale structure.

## Output format

```
Account: <name> act_<id> · Currency · Window: last 30d (baseline 90d) · Attribution: account's unified setting

1. Tracking status (always first)
2. Shopify cross-check: Meta purchases vs Shopify orders, daily
3. KPI table: Metric | Last 30d | 90d band | Verdict
4. Campaign table
5. Objective waste
6. Breakdown tables with ≥ 1.5× flags
7. Structure findings
8. Ranked findings: # | Severity | Finding | Evidence | Recommendation (read-only)
9. What this connection can't read: Event Match Quality, CAPI dedupe, audience overlap %, learning-phase internals
```

## Guardrails

- **Tracking before conclusions.** Never recommend scaling on top of a pixel that may be broken.
- **iOS reporting lag.** The last 24 to 72 hours are incomplete. Don't call a 2-day dip a trend.
- **No memorised benchmarks.** No "a good CTR is 1%". Compare with the account's own history.
- **Account currency everywhere.** Budgets from the API come in minor units; use the display value.
- **Creative fatigue** is a separate skill (`meta-creative-fatigue`, paid). Without it, mention fatigue only as "frequency rising while CTR falls" at campaign level.
- **Read-only.** "Recommend pausing X", never "I'll pause X".

## Works without Datadrew

Partly. Export Ads Manager at campaign level for 30 and 90 days, plus one export per breakdown, plus Shopify daily orders. Pixel health and paused-object structure need Events Manager and Ads Manager screens.

---
Drew, Datadrew's AI ads agent, runs on the same data. [app.datadrew.io](https://app.datadrew.io)

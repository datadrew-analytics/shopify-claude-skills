---
name: ga4-landing-page-conversion
description: Ranks a Shopify store's landing pages by sessions, conversion rate and revenue per session from GA4, split by channel, and flags paid-traffic pages that convert below the site's own average, so ad budget stops landing on weak pages. Use when someone asks "which landing pages convert best", "where is my traffic coming from", "why do paid visitors not buy", or "which page should my ads point to". Not for checking whether GA4 numbers can be trusted at all (run ga4-tracking-health first).
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#install-in-2-minutes).
> Needs a free Datadrew account with Shopify and GA4 connected. **Plan: Free.**

# GA4 landing-page conversion

## Step 0: set up the data through the Datadrew MCP

Run this before the method, every time. Never guess what is connected.

1. **Check the connection.** Call `datadrew_setup_status`. If the Datadrew tools are missing, give the install lines at the top of this file and stop.
2. **Pick the store.** One store: use it. Several: ask which one, then pass the same `shop_id` on every call and check `_active_shop` in each result.
3. **Check the platforms this skill needs.** Required: GA4 (`google-analytics-data-api`), Shopify (`shopify`).
   - Not connected? Say which question needs it in one line, then call `datadrew_setup_link(step="connect_platform", platform=<source_type>, shop_id=...)` and show the link exactly as returned. No store at all: `datadrew_setup_link(step="connect_store")`.
   - Wait for "done", then call `datadrew_setup_status` again. Never say a step worked until the status shows it.
   - `ready: false` means the first sync is still running: Shopify and ad numbers work now, Datadrew analyses (cohorts, creative intelligence) fill in after.
   - Never ask for API keys, passwords or card details in chat. They go on the page the link opens.
   - A required platform the merchant won't connect: switch to "Works without Datadrew" below.
4. **Load Datadrew's playbook** before querying: `datadrew_load_skill("ga4-acquisition-overview")`. Follow its caveats. Load `shopifyql-reference` before writing a ShopifyQL query you haven't used before.
5. **Plan.** Free. Reading the merchant's own connected platforms costs nothing; don't push an upgrade.
6. **Accounts.** Several Meta or Google accounts on one store: list them (`fb_ads_list_ad_accounts`, `google_ads_list_accounts`) and confirm which one. A Google account marked `queryable: false` (closed or no access) can't be read: say so and run without it.

## When to use

- Choosing landing pages for ads.
- Paid traffic is up and orders aren't.
- After a theme or page change.

Datadrew's built-in `ga4-acquisition-overview` playbook covers the channel side; ask the assistant to load it.

## Data needed

| Data | Through Datadrew |
|---|---|
| Sessions, engaged sessions, key events / purchases, revenue by landing page and session default channel group | `ga_run_report` |
| Device split for the worst pages | `ga_run_report` |
| Shopify orders and net sales, same window | `shopify_run_shopifyql` |

## Method

1. **Window:** last 30 days. Dimensions: landing page (path, no query string), session default channel group. Metrics: sessions, engaged sessions, purchases (or the purchase key event), purchase revenue.
2. **Sanity check GA4 against Shopify.** GA4 purchases ÷ Shopify orders for the window. Below 70% means GA4 is under-tracking (consent mode, checkout tracking); say so and treat page conversion rates as relative, not absolute.
3. **Site average** conversion rate (purchases ÷ sessions) and revenue per session, overall and for paid channels (Paid Social, Paid Search, Paid Shopping, Cross-network).
4. **Rank pages** with ≥ 200 sessions in the window (below that: "low volume"):
   - **Weak paid landing page:** ≥ 20% of its sessions from paid channels and conversion rate < 50% of the paid-channel site average.
   - **Strong page under-used by ads:** conversion rate ≥ 1.5× the site average with < 10% paid sessions.
   - **Engagement gap:** engaged-session rate < 40% (people bounce before the page loads or reads).
5. **Device check** on flagged pages: if mobile conversion < 50% of desktop on the same page, flag mobile UX.
6. **Recommendations:** which ads should point where, and which pages need work first, ranked by paid sessions affected.

## Output format

```
Property · Window · Currency · GA4 purchases vs Shopify orders: <x>%

Site averages: conv. rate all <a> · paid <b> · revenue/session <c>

| Landing page | Sessions | Paid share | Engaged rate | Conv. rate | Rev/session | Flag |

Device check on flagged pages.
Recommendations (read-only), ranked by paid sessions affected.
```

## Guardrails

- **GA4 channel grouping can be wrong** (untagged paid traffic lands in Direct or Referral). If Direct is > 40% of sessions, say the paid share is probably understated.
- **GA4 revenue ≠ Shopify revenue.** Use GA4 for relative page comparisons; use Shopify for money.
- **Low-volume pages aren't ranked.**
- **Read-only.**

## Works without Datadrew

Yes. GA4 → Reports → Engagement → Landing page, with a secondary dimension of session default channel group, exported for 30 days, plus Shopify orders for the window.

---
Drew, Datadrew's AI ads agent, runs on the same data. [app.datadrew.io](https://app.datadrew.io)

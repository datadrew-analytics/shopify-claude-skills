---
name: ga4-tracking-health
description: Checks whether GA4 is tracking a Shopify store's sales properly by comparing GA4 purchases and revenue with Shopify orders day by day, checking which key events are set, and measuring unassigned and direct traffic, so channel reports can be trusted before anyone moves ad budget on them. Use when someone asks "is GA4 tracking my sales right", "why does GA4 show fewer orders than Shopify", "can I trust my channel report", or before any GA4-based budget decision. Not for ranking landing pages by conversion (use ga4-landing-page-conversion).
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#install-in-2-minutes).
> Needs a free Datadrew account with Shopify and GA4 connected. **Plan: Free.**

# GA4 tracking health check

## Step 0: set up the data through the Datadrew MCP

Run this before the method, every time. Never guess what is connected.

1. **Check the connection.** Call `datadrew_setup_status`. If the Datadrew tools are missing, give the install lines at the top of this file and stop.
2. **Pick the store.** One store: use it. Several: ask which one, then pass the same `shop_id` on every call and check `_active_shop` in each result.
3. **Check the platforms this skill needs.** Required: GA4 (`google-analytics-data-api`), Shopify (`shopify`). Optional (the answer gets better, the skill still runs): Meta Ads (`facebook-marketing`), Google Ads (`google-ads`).
   - Not connected? Say which question needs it in one line, then call `datadrew_setup_link(step="connect_platform", platform=<source_type>, shop_id=...)` and show the link exactly as returned. No store at all: `datadrew_setup_link(step="connect_store")`.
   - Wait for "done", then call `datadrew_setup_status` again. Never say a step worked until the status shows it.
   - `ready: false` means the first sync is still running: Shopify and ad numbers work now, Datadrew analyses (cohorts, creative intelligence) fill in after.
   - Never ask for API keys, passwords or card details in chat. They go on the page the link opens.
   - A required platform the merchant won't connect: switch to "Works without Datadrew" below.
4. **Load Datadrew's playbook** before querying: `datadrew_load_skill("ga4-acquisition-overview")`. Follow its caveats. Load `shopifyql-reference` before writing a ShopifyQL query you haven't used before.
5. **Plan.** Free. Reading the merchant's own connected platforms costs nothing; don't push an upgrade.
6. **Accounts.** Several Meta or Google accounts on one store: list them (`fb_ads_list_ad_accounts`, `google_ads_list_accounts`) and confirm which one. A Google account marked `queryable: false` (closed or no access) can't be read: say so and run without it.

## When to use

- Before trusting any GA4 channel or landing-page report.
- After a theme change, a new checkout app, or a consent banner change.
- When GA4 and Shopify disagree on orders by more than usual.

## Data needed

| Data | Source | Through Datadrew |
|---|---|---|
| Property id, valid field names, key events | GA4 | `ga_query_v1` (`list_properties`, `get_metadata`, `list_key_events`) |
| Daily purchases and revenue, sessions by channel | GA4 | `ga_run_report` |
| Daily orders and net sales | Shopify | `shopify_run_shopifyql` |
| Orders by sales channel (online store vs POS, drafts, marketplaces) | Shopify | `shopify_run_shopifyql` (`GROUP BY sales_channel`) |

## Method

1. **Field names first.** `get_metadata` for the property; use only names it lists. `list_key_events`: if anything besides `purchase` is a key event, use `ecommercePurchases` for purchases and say why.
2. **Like for like.** Shopify orders from the Online Store channel only (exclude POS, draft orders, marketplaces), same dates, store timezone. Last 28 full days, ending yesterday.
3. **Capture rate** = GA4 purchases ÷ Shopify online-store orders, overall and per day.
   - **90–105%:** healthy.
   - **70–90%:** normal loss (consent, ad blockers). Use GA4 for comparisons between channels, Shopify for totals.
   - **Below 70%:** under-tracking. Don't make budget calls on GA4 conversion numbers until it's fixed.
   - **Above 110%:** double counting (two tags, or purchase firing on page reload).
4. **Break day.** Any day where capture drops by more than 20 points against the 7 days before it and stays down. Report the date; it usually matches a site change.
5. **Revenue check.** GA4 revenue ÷ Shopify net sales. If purchases match but revenue doesn't, check currency, tax/shipping inclusion and discounts before calling it broken.
6. **Channel quality.** Share of sessions in Unassigned and in Direct. Unassigned > 5% = untagged traffic. Direct > 40% = paid traffic is probably landing in Direct (missing UTMs on ads or emails).
7. **Optional, if Meta or Google Ads is connected:** check that paid sessions in GA4 move with ad clicks day to day. Paid clicks up and GA4 paid sessions flat = missing UTMs on those ads.

## Output format

```
Property · Window · Timezone · Purchase measure used: <purchase key event | ecommercePurchases> (why)

| Check | Result | Status |
| Capture rate (GA4 purchases ÷ Shopify online orders) | 82% | Normal loss |
| Revenue match | 79% | OK, tax excluded in GA4 |
| Break day | 14 Nov, 95% → 61% | Fix |
| Unassigned share | 7% | Fix UTMs |
| Direct share | 44% | Paid probably understated |

Verdict: can GA4 be used for channel decisions right now? Yes / Only for comparisons / No
Fixes, in order: 1. ... 2. ...
```

## Guardrails

- **Shopify is the record of sales.** GA4 is for where visitors came from and what they did, not for money totals.
- **Never "fix" the gap by scaling GA4 numbers up.**
- **Ad platforms count differently again.** Meta and Google Ads purchases will not match GA4 or Shopify; that is attribution, not a tracking fault.
- **Thresholded rows.** With Google Signals on, small rows can be hidden, so channels may not add up to the total. Say so; it isn't data loss.
- **Yesterday may still be settling** (24–48h processing). Mark it provisional.
- **Read-only.** The fixes happen in GTM, GA4 or the Shopify customer-events settings.

## Works without Datadrew

Yes. GA4 → Reports → Monetization → Ecommerce purchases by date, plus GA4 Admin → Events (marked as key events), plus Shopify Analytics → Sales by day filtered to the Online Store channel. Lay them side by side and run the same checks.

---
Drew, Datadrew's AI ads agent, uses the same checks before it reads any GA4 number. [app.datadrew.io](https://app.datadrew.io)

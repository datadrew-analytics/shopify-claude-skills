---
name: pmax-product-leak
description: Finds where Google Performance Max (and Standard Shopping) spend leaks at product level, joining Google's per-product spend and conversions to Shopify stock and margin, so it catches zero-conversion products, out-of-stock products and low-margin products that PMax keeps funding. Use when someone asks "where is PMax wasting money", "which products does Performance Max spend on", "PMax product report", or "should I exclude products from PMax". Not for Search campaign search-term waste (use google-search-term-waste).
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#install-in-2-minutes).
> Needs a free Datadrew account with Shopify and Google Ads connected. **Plan: Free.**

# PMax product leak

## Step 0: set up the data through the Datadrew MCP

Run this before the method, every time. Never guess what is connected.

1. **Check the connection.** Call `datadrew_setup_status`. If the Datadrew tools are missing, give the install lines at the top of this file and stop.
2. **Pick the store.** One store: use it. Several: ask which one, then pass the same `shop_id` on every call and check `_active_shop` in each result.
3. **Check the platforms this skill needs.** Required: Google Ads (`google-ads`), Shopify (`shopify`).
   - Not connected? Say which question needs it in one line, then call `datadrew_setup_link(step="connect_platform", platform=<source_type>, shop_id=...)` and show the link exactly as returned. No store at all: `datadrew_setup_link(step="connect_store")`.
   - Wait for "done", then call `datadrew_setup_status` again. Never say a step worked until the status shows it.
   - `ready: false` means the first sync is still running: Shopify and ad numbers work now, Datadrew analyses (cohorts, creative intelligence) fill in after.
   - Never ask for API keys, passwords or card details in chat. They go on the page the link opens.
   - A required platform the merchant won't connect: switch to "Works without Datadrew" below.
4. **Load Datadrew's playbook** before querying: `datadrew_load_skill("gads-account-audit")`. Follow its caveats. Load `shopifyql-reference` before writing a ShopifyQL query you haven't used before.
5. **Plan.** Free. Reading the merchant's own connected platforms costs nothing; don't push an upgrade.
6. **Accounts.** Several Meta or Google accounts on one store: list them (`fb_ads_list_ad_accounts`, `google_ads_list_accounts`) and confirm which one. A Google account marked `queryable: false` (closed or no access) can't be read: say so and run without it.

## When to use

- PMax ROAS looks fine overall but profit doesn't.
- Before restructuring asset groups or listing groups.
- During a sale, when stock is moving fast.

## Data needed

| Data | Source | Through Datadrew |
|---|---|---|
| Spend, clicks, conversions, value per product item, per campaign | Google Ads | `google_ads_run_gaql` on `shopping_performance_view` |
| Campaign totals and channel type | Google Ads | `google_ads_run_gaql` on `campaign` |
| Stock per variant | Shopify | `shopify_get_inventory_levels` |
| Net sales per product and unit cost or margin | Shopify / merchant | `shopify_run_shopifyql`, `shopify_run_graphql` |

Example GAQL (last 30 days):

```
SELECT campaign.name, campaign.advertising_channel_type,
  segments.product_item_id, segments.product_title,
  metrics.cost_micros, metrics.clicks, metrics.conversions, metrics.conversions_value
FROM shopping_performance_view
WHERE segments.date DURING LAST_30_DAYS
ORDER BY metrics.cost_micros DESC
LIMIT 500
```

## Method

1. **Coverage.** For each PMax campaign: product-level cost (sum from `shopping_performance_view`) ÷ campaign cost. The rest is spend on non-shopping placements, which can't be tied to a product. Report it as its own line.
2. **Account cost per conversion** for the window = total cost ÷ total conversions across these campaigns.
3. **Match** item ids to Shopify variants (the feed usually uses the variant id or SKU; say which you used and how many items didn't match).
4. **Flag products:**
   - **Zero-conversion leak:** conversions = 0 and cost ≥ 2× account cost per conversion.
   - **Stockout leak:** available ≤ 0 (or days of cover < 7) and cost > 0 in the last 7 days.
   - **Below break-even:** platform ROAS < 1 ÷ product margin (needs margin; see `profit-roas-by-product`). Only for products with ≥ 15 conversions; mark the rest "too few conversions".
   - **Concentration:** top 5 products take > 70% of product-level cost. Not wrong by itself; say what share of conversions they bring.
   - **Starved organic winners:** products in the top 20 by Shopify net sales with < 0.5% of product-level cost.
5. **Total each flag** in currency and as % of PMax spend.

## Output format

```
Account · Currency · Window · Product-level coverage: <x>% of PMax spend · Unmatched items: <n>

Summary: leak total <amount> (<y>% of PMax spend): zero-conversion <a> · stockout <b> · below break-even <c>

| Product | Campaign | Cost | Conv. | Conv. value | ROAS | Available | Margin | Flag |

Starved organic winners: ...
Non-product PMax spend: <amount> (not attributable to products)
Recommendations (read-only): listing-group exclusions, a separate asset group for heroes, feed availability fixes.
```

## Guardrails

- **Conversion value is Google-attributed**, and overlaps with Meta and email. Don't add platforms together.
- **Conversion lag.** Don't condemn products whose spend is mostly in the last 7 days.
- **Feed availability.** If Shopify says out of stock but Google is still serving, the feed sync is the fix, not only the campaign.
- **Low volume is noise.** Same floor logic as search terms.
- **Read-only.** Exclusions are made in Google Ads by the merchant.

## Works without Datadrew

Yes. Google Ads → Products report (segmented by campaign), Shopify inventory export and sales by product, plus your margins.

---
Drew, Datadrew's AI ads agent, runs on the same data. [app.datadrew.io](https://app.datadrew.io)

---
name: hero-dormant-products
description: Splits a Shopify catalogue into heroes, rising products, dormant products and "organic winners with no ads" by comparing each product's sales trend with the ad spend behind it. Use when someone asks "which products should I advertise", "what's selling without ads", "which products are dying", or "where should new budget go". Not for profit after ad spend (use profit-roas-by-product) or stock-outs (use out-of-stock-ad-spend).
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#install-in-2-minutes).
> Needs a free Datadrew account with your Shopify store connected. **Plan: Free.**

# Hero and dormant product finder

## Step 0: set up the data through the Datadrew MCP

Run this before the method, every time. Never guess what is connected.

1. **Check the connection.** Call `datadrew_setup_status`. If the Datadrew tools are missing, give the install lines at the top of this file and stop.
2. **Pick the store.** One store: use it. Several: ask which one, then pass the same `shop_id` on every call and check `_active_shop` in each result.
3. **Check the platforms this skill needs.** Required: Shopify (`shopify`), Meta Ads (`facebook-marketing`). Optional (the answer gets better, the skill still runs): Google Ads (`google-ads`).
   - Not connected? Say which question needs it in one line, then call `datadrew_setup_link(step="connect_platform", platform=<source_type>, shop_id=...)` and show the link exactly as returned. No store at all: `datadrew_setup_link(step="connect_store")`.
   - Wait for "done", then call `datadrew_setup_status` again. Never say a step worked until the status shows it.
   - `ready: false` means the first sync is still running: Shopify and ad numbers work now, Datadrew analyses (cohorts, creative intelligence) fill in after.
   - Never ask for API keys, passwords or card details in chat. They go on the page the link opens.
   - A required platform the merchant won't connect: switch to "Works without Datadrew" below.
4. **Load Datadrew's playbook** before querying: `datadrew_load_skill("shopifyql-reference")`. Follow its caveats. Load `shopifyql-reference` before writing a ShopifyQL query you haven't used before.
5. **Plan.** Free. Reading the merchant's own connected platforms costs nothing; don't push an upgrade.
6. **Accounts.** Several Meta or Google accounts on one store: list them (`fb_ads_list_ad_accounts`, `google_ads_list_accounts`) and confirm which one. A Google account marked `queryable: false` (closed or no access) can't be read: say so and run without it.

## When to use

- Monthly budget planning.
- Before a sale, to pick which products to push.
- When ad spend is concentrated on one product and nobody remembers why.

## Data needed

| Data | Source | Through Datadrew |
|---|---|---|
| Net sales and units per product, last 90 days by month | Shopify | `shopify_run_shopifyql` |
| Stock per product | Shopify | `shopify_get_inventory_levels` |
| Ad spend per product, last 30 days | Meta Ads, Google Ads | `fb_ads_run_insights` (`product_id` breakdown on catalog ads), `google_ads_run_gaql` (`shopping_performance_view`) |

## Method

1. **Sales trend.** Net sales per product for the last 90 days, split into three 30-day blocks (M-3, M-2, M-1). Keep products with any sales in the 90 days.
2. **Share and trend.**
   - Revenue share = product's M-1 net sales ÷ store M-1 net sales.
   - Trend = M-1 ÷ average of M-3 and M-2.
3. **Ad share** = product's 30-day ad spend (Meta + Google, mapped as in `out-of-stock-ad-spend`) ÷ total mapped spend.
4. **Classify:**
   - **Hero:** revenue share ≥ 10% or in the top 5 by M-1 net sales.
   - **Rising:** trend ≥ 1.3 and M-1 net sales ≥ 1% of store sales.
   - **Fading:** trend ≤ 0.7 and was a hero or top 20 in M-3.
   - **Dormant:** sold in M-3 but < 0.2% of store sales in M-1, still in stock.
   - **Organic winner, no ads:** revenue share ≥ 2% and ad share < 0.5%.
   - **Over-funded:** ad share > 2× revenue share.
5. **Stock check.** For any product you suggest pushing, show days of cover (available ÷ average daily units in M-1). Don't recommend pushing anything with < 21 days of cover.

## Output format

```
Shop · Windows (M-3, M-2, M-1 dates) · Currency · Unmapped ad spend: <x>

Heroes          | Product | M-1 sales | Share | Trend | Ad share | Days of cover |
Rising          | ...
Fading          | ...
Organic winners with no ads | ...
Over-funded     | ...
Dormant (in stock) | ...

Recommendations (read-only), each with the number behind it.
```

## Guardrails

- **Seasonality.** A 90-day window across a sale or a season change makes trend ratios noisy. Name the sale or season if one falls inside.
- **Stockouts fake "fading".** If a product hit zero stock in M-1, it is a supply problem, not a demand one.
- **Ad share uses mapped spend only.** Brand, prospecting and video campaigns that don't name a product are unmapped; say what share that is.
- **Bundles.** If bundles are sold as separate products, the hero may be hidden inside them. Ask.
- **Read-only.**

## Works without Datadrew

Yes. Shopify "Sales by product" exports for three 30-day windows, the inventory export, and product-level spend from Meta (catalog breakdown) and Google (Shopping "Products" report).

---
Drew, Datadrew's AI ads agent, runs on the same data. [app.datadrew.io](https://app.datadrew.io)

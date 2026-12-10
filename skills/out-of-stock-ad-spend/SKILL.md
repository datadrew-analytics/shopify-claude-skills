---
name: out-of-stock-ad-spend
description: Finds Meta and Google ad spend that is still pointing at Shopify products that are out of stock or about to run out, by joining live inventory to product-level ad spend. Use when someone asks "am I advertising products I can't ship", "which ads point at sold-out products", "how many days of stock do I have", or before any "scale this product" recommendation. Not for product profitability (use profit-roas-by-product) or broader PMax product waste (use pmax-product-leak).
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#install-in-2-minutes).
> Needs a free Datadrew account with your Shopify store connected. **Plan: Free.**

# Out-of-stock ad spend check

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
4. **Load Datadrew's playbook** before querying: `datadrew_load_skill("inventory-stockout-risk")`. Follow its caveats. Load `shopifyql-reference` before writing a ShopifyQL query you haven't used before.
5. **Plan.** Free. Reading the merchant's own connected platforms costs nothing; don't push an upgrade.
6. **Accounts.** Several Meta or Google accounts on one store: list them (`fb_ads_list_ad_accounts`, `google_ads_list_accounts`) and confirm which one. A Google account marked `queryable: false` (closed or no access) can't be read: say so and run without it.

## When to use

- Weekly, and every day during a sale.
- Before recommending more budget for any product.
- When a hero product has "continue selling when out of stock" turned on.

This check needs two data sets that normally live in different tools: Shopify inventory and ad spend per product. An ads-only connector can't do it, and neither can a store-only connector.

## Data needed

| Data | Source | Through Datadrew |
|---|---|---|
| Units sold per product, last 28 days | Shopify | `shopify_run_shopifyql` |
| Available stock per variant | Shopify | `shopify_get_inventory_levels` |
| Meta spend per product (catalog / Advantage+ catalog ads) | Meta Ads | `fb_ads_run_insights` with the `product_id` breakdown |
| Meta spend on non-catalog ads that name a product | Meta Ads | `fb_ads_graph_read` on the ad's creative |
| Google Shopping / PMax spend per product | Google Ads | `google_ads_run_gaql` on `shopping_performance_view` |
| Restock lead time in days | Ask the merchant | |

Datadrew's built-in `inventory-stockout-risk` playbook covers the Meta side of this method. Ask the assistant to load it.

## Method

1. **Velocity.** Units sold per product over the last 28 days (exclude today). Average daily units = units ÷ 28. Keep the top 50 sellers plus anything that got ad spend in step 4.
2. **Stock.** Sum `available` across each product's variants. Record `on_hand` too.
3. **Days of cover** = available ÷ average daily units. Classify each product:
   - **Out of stock:** available ≤ 0 and the product sold in the window.
   - **At risk:** days of cover < restock lead time. If the merchant gives no lead time, use **14 days** and say so.
   - **Committed backlog:** on_hand > 0 but available = 0 (stock tied up in unfulfilled orders).
   - **Not tracked:** inventory tracking is off. Never guess stock for these.
4. **Spend per product, last 7 days.**
   - Meta catalog ads: ad-level insights with the `product_id` breakdown. Shopify catalogs usually embed the Shopify product and variant id in Meta's product id; match only where it does.
   - Meta non-catalog ads: match only when the ad name or landing page clearly names one product.
   - Google: `shopping_performance_view` with `segments.product_item_id` (covers Shopping and Performance Max shopping placements). Match the item id to the Shopify variant id or SKU used in the feed.
   - Put all spend you could not map to a product on its own line. Never spread it across products.
5. **Rank** flagged products by 7-day spend still pointing at them, then by revenue at risk (average daily net sales × days with no stock before the restock lands).
6. **Severity:**
   - **Pause now:** available ≤ 0, backorders off, any spend in the last 7 days.
   - **Cap:** available ≤ 0 with backorders on. Cap spend to the units you can fulfil inside your promised ship time.
   - **Slow down:** days of cover < lead time and spend share > 5% of the platform's 7-day spend.
   - **Restock:** units needed = average daily units × (lead time + 14 days of buffer) − available.

## Output format

```
Shop: <name> · Sales window: <dates> · Stock read: <timestamp> · Lead time used: <n> days (<given | default>) · Currency: <code>

| Product | Units/day | Available | Days of cover | 7d Meta spend | 7d Google spend | Status | Action |
|---|---|---|---|---|---|---|---|

Unmapped spend (could not be tied to a product): Meta <x> · Google <y>
Not tracked: <list>

Top 3 actions, most urgent first:
1. ...
```

## Guardrails

- **Catalog / DPA caveat.** Dynamic product ads pick products from the catalog at delivery time. If the catalog still lists a sold-out product as in stock, Meta keeps serving it. Recommend checking the catalog's availability sync, not only the ads.
- **Velocity is distorted by stockouts.** A product that was out of stock for part of the 28 days looks slower than it is. Say so when available hit 0 inside the window.
- **Shopify stock only.** A 3PL or warehouse system (Unicommerce, for example) may hold different numbers. If Unicommerce is connected, use its inventory view and say which source you used.
- **Approximate matches are labelled approximate.** An unmatched ad stays unmatched.
- **Read-only.** Recommend pausing or capping. Changes happen in Ads Manager and Google Ads, by the merchant.

## Works without Datadrew

Partly. Export inventory (Products → Export, with inventory), a 28-day sales-by-product report, Meta Ads Manager at ad level with the product breakdown for catalog campaigns, and Google Ads' Shopping "Products" report. Paste all four and run the same method. The exports go stale the moment you take them, so re-pull daily during a sale.

---
Drew, Datadrew's AI ads agent, runs on the same data and checks this daily. [app.datadrew.io](https://app.datadrew.io)

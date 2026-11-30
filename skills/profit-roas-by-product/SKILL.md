---
name: profit-roas-by-product
description: Ranks Shopify products by profit after ad spend instead of by ROAS, using product-level Meta and Google spend, Shopify net sales and the product's unit cost or margin. Use when someone asks "which products actually make money after ads", "what's my break-even ROAS", "should I scale this product", or "is my 3x ROAS profitable".
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#quickstart).
> Needs a free Datadrew account with your Shopify store connected. **Plan: Free.**

# Profit-aware ROAS by product

## When to use

- Deciding which products get next month's budget.
- A product has "good ROAS" but the P&L doesn't show it.
- Setting a per-product target ROAS for a media buyer.

## Data needed

| Data | Source | Through Datadrew |
|---|---|---|
| Net sales, units, discounts, returns per product | Shopify | `shopify_run_shopifyql` |
| Unit cost per variant (if entered in Shopify) | Shopify | `shopify_run_graphql` (inventory item unit cost) |
| Meta spend and attributed purchase value per product (catalog ads) | Meta Ads | `fb_ads_run_insights` with the `product_id` breakdown |
| Google Shopping / PMax spend and conversion value per product | Google Ads | `google_ads_run_gaql` on `shopping_performance_view` |
| Gross margin %, shipping and payment fees per order | Ask the merchant if unit cost is missing | |

## Method

1. **Window.** Default last 30 full days. Exclude the last 3 days of platform conversions (attribution lag) or say they are incomplete.
2. **Margin per product.**
   - If unit cost exists for ≥ 80% of the product's sold variants: margin % = (net sales − units × unit cost) ÷ net sales.
   - Otherwise ask for a margin % per product or one blended margin. Label every result "margin supplied by merchant" or "blended margin".
   - Subtract shipping and payment fees if the merchant gives them (as % of revenue or per order).
3. **Break-even ROAS** per product = 1 ÷ contribution margin %. Example: 40% margin → break-even 2.5x.
4. **Product spend.** Meta catalog spend by product id plus Google `shopping_performance_view` cost by item id, matched to Shopify product ids. Spend from non-catalog ads only counts when the ad clearly names one product. All other spend is "unallocated" and stays on its own line.
5. **Two ROAS views per product**, side by side:
   - **Platform ROAS** = platform-attributed conversion value ÷ product spend (Meta and Google reported separately; never add the two platforms' attributed revenue together, they overlap).
   - **Store view** = Shopify net sales for the product ÷ product spend. This includes organic and returning-customer sales, so it is an upper bound.
6. **Profit after ads** = attributed revenue × contribution margin − product spend. Use the platform-attributed revenue for the verdict and show the store view as context.
7. **Verdict** (only for products with ≥ 15 attributed purchases in the window; below that mark "too few purchases to judge" with the count):
   - **Losing:** platform ROAS < break-even ROAS.
   - **Thin:** between 1.0x and 1.3x of break-even.
   - **Profitable:** > 1.3x of break-even.
   - **Organic-led:** store view > 3x platform ROAS (most sales are not coming from the ads; budget may not be the lever).

## Output format

```
Shop · Window · Currency · Margin source (unit cost | supplied | blended) · Attribution: each platform's own setting

| Product | Spend (Meta / Google) | Purchases | Platform ROAS | Store-view ROAS | Margin % | Break-even ROAS | Profit after ads | Verdict |
|---|---|---|---|---|---|---|---|---|

Unallocated spend: <x> (<y>% of total), not included above.
Products with spend but < 15 purchases: <list with counts>

Three moves, read-only:
1. ...
```

## Guardrails

- **Product-level, not ad-level.** This ranks products. It does not compute LTV, CAC or profit per campaign, ad or creative; there is no ad-to-order join.
- **Attributed revenue overlaps across platforms.** Report Meta and Google separately.
- **Unit cost may be hidden.** Cost fields follow the connected user's Shopify permissions. If they come back empty, say so and ask for margins; never estimate cost.
- **Returns.** If the category returns heavily (apparel), net sales after returns can trail the window by weeks. Say so.
- **Read-only.** You recommend budget moves; the merchant makes them.

## Works without Datadrew

Yes. Export Shopify "Sales by product" and the products CSV with "Cost per item", Meta Ads Manager ad-level with the product breakdown for catalog campaigns, and Google Ads' Shopping "Products" report. Paste them with your margin assumptions and run the same method.

---
Drew, Datadrew's AI ads agent, runs on the same data. [app.datadrew.io](https://app.datadrew.io)

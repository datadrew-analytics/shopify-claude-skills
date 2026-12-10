---
name: sale-post-mortem
description: Post-mortem for a Shopify sale or promo period (BFCM, a festive sale, a flash sale) that compares the sale window with a clean baseline across Shopify revenue, discounting, products, ad spend and email, and separates real lift from pulled-forward demand. Use when someone asks "how did Black Friday go", "was the sale worth it", "what should we do differently next sale", or "did the discount pay". Not for deciding a discount before launch (use discount-break-even).
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#install-in-2-minutes).
> Needs a free Datadrew account with your Shopify store connected. **Plan: Free.** The new-vs-returning split and creative fatigue read need a paid plan; the skill runs without them and says so.

# Sale post-mortem (BFCM and other sales)

## Step 0: set up the data through the Datadrew MCP

Run this before the method, every time. Never guess what is connected.

1. **Check the connection.** Call `datadrew_setup_status`. If the Datadrew tools are missing, give the install lines at the top of this file and stop.
2. **Pick the store.** One store: use it. Several: ask which one, then pass the same `shop_id` on every call and check `_active_shop` in each result.
3. **Check the platforms this skill needs.** Required: Shopify (`shopify`), Meta Ads (`facebook-marketing`). Optional (the answer gets better, the skill still runs): Google Ads (`google-ads`), Klaviyo (`klaviyo`).
   - Not connected? Say which question needs it in one line, then call `datadrew_setup_link(step="connect_platform", platform=<source_type>, shop_id=...)` and show the link exactly as returned. No store at all: `datadrew_setup_link(step="connect_store")`.
   - Wait for "done", then call `datadrew_setup_status` again. Never say a step worked until the status shows it.
   - `ready: false` means the first sync is still running: Shopify and ad numbers work now, Datadrew analyses (cohorts, creative intelligence) fill in after.
   - Never ask for API keys, passwords or card details in chat. They go on the page the link opens.
   - A required platform the merchant won't connect: switch to "Works without Datadrew" below.
4. **Load Datadrew's playbook** before querying: `datadrew_load_skill("shopify-revenue-review")`, then `datadrew_load_skill("inventory-stockout-risk")`. Follow its caveats. Load `shopifyql-reference` before writing a ShopifyQL query you haven't used before.
5. **Plan.** Free. Reading the merchant's own connected platforms costs nothing; don't push an upgrade.
6. **Accounts.** Several Meta or Google accounts on one store: list them (`fb_ads_list_ad_accounts`, `google_ads_list_accounts`) and confirm which one. A Google account marked `queryable: false` (closed or no access) can't be read: say so and run without it.

## When to use

- 7 to 14 days after a sale ends (so the post-sale dip is visible).
- Planning the next sale.

## Data needed

| Data | Source | Through Datadrew |
|---|---|---|
| Daily net sales, orders, AOV, discounts, returns | Shopify | `shopify_run_shopifyql` |
| Sales by product and by discount code | Shopify | `shopify_run_shopifyql`, `shopify_run_graphql` |
| Daily spend, purchases, ROAS by campaign | Meta, Google | `fb_ads_run_insights`, `google_ads_run_gaql` |
| Campaign and flow revenue | Klaviyo (if connected) | `klaviyo_query_v1` |
| Stock during the sale | Shopify | `shopify_get_inventory_levels` |
| New vs returning (paid) | Datadrew analytics | `datadrew_cohort_new_vs_returning` |

## Method

1. **Define three windows** and write them down before you query:
   - **Pre-sale:** the 14 days before the sale started (watch for a "waiting for the sale" dip).
   - **Sale:** first to last day of the offer.
   - **Post-sale:** 14 days after.
   - **Baseline:** daily average net sales of the 4 weeks before the pre-sale window, matched by weekday where possible.
2. **Lift.** Sale-window net sales − baseline × sale days. Then subtract the pre-sale dip (baseline × pre-sale days − actual pre-sale sales, if positive) and the post-sale dip the same way. The remainder is **net incremental sales**. Report all three numbers.
3. **Discount cost.** Total discounts in the sale window, and discount as % of gross sales. Compare with the baseline discount rate.
4. **Margin check.** Contribution = net sales − cost of goods − ad spend. Cost of goods = units × unit cost (from Shopify, or supplied by the merchant). If the merchant only gives a full-price margin %, cost of goods = gross sales before discounts × (1 − margin %); never apply a full-price margin % to discounted net sales, that overstates profit. Compare sale contribution per day with baseline contribution per day. A sale that lifted revenue 2x but cut contribution per day is a loss.
5. **Ads.** Spend, purchases, platform ROAS and CPM in the sale window vs baseline, per platform. CPM up > 40% vs baseline is normal for BFCM; ROAS falling below the product's break-even (see `profit-roas-by-product`) is not.
6. **Products.** Top 10 products by sale-window units; for each, sale units vs baseline units and whether it hit zero stock during the sale (lost sales).
7. **Email.** Klaviyo campaign revenue sent during the window, and flow revenue (abandoned checkout, browse). Klaviyo revenue overlaps with ad-platform revenue; never add them.
8. **Customers (paid).** New vs returning share in the sale window vs baseline. Without the paid plan, say "not available on this plan" and skip.
9. **Creative (paid).** Which ads reached fatigue during the sale. Only grade ads with ≥ 15 purchases and ≥ 5 delivery days.

## Output format

```
Sale: <name> <dates> · Baseline: <dates> · Currency · Margin used: <x% | not given>

Headline (3 lines): net incremental sales, contribution vs baseline, the one thing to change next time.

| Metric | Baseline/day | Pre-sale/day | Sale/day | Post-sale/day |
| Net sales | Orders | AOV | Discount % | Ad spend | Platform ROAS (Meta / Google) | CPM |

Products: top 10 with units vs baseline and stockout flag.
Email: campaign revenue, flow revenue (Klaviyo-attributed).
Customers (paid): new vs returning share.
Next-sale checklist: 5 bullets, each tied to a number above.
```

## Guardrails

- **Attribution lag.** Don't finalise ad numbers until 7 days after the sale.
- **Discount codes vs automatic discounts** show up differently in Shopify reports. Use total discounts, not code counts.
- **Pulled-forward demand is the main trap.** Always show pre- and post-sale dips.
- **No external benchmarks.** "Good" means "vs this store's own baseline".
- **Read-only.**

## Works without Datadrew

Yes. Shopify daily sales export for the 10 weeks around the sale, sales by product, discount report, Meta and Google daily campaign exports, Klaviyo campaign export.

---
Drew, Datadrew's AI ads agent, runs on the same data. [app.datadrew.io](https://app.datadrew.io)

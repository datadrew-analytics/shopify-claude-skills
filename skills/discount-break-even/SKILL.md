---
name: discount-break-even
description: Works out how many extra orders a Shopify discount needs to break even on gross profit, then checks the store's own history to see whether past discounts actually delivered that lift. Use when someone asks "should we run 20% off", "does this discount pay for itself", "what's the break-even on a sale", or "price cut vs free shipping". Not for judging a sale that already ran (use sale-post-mortem).
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#install-in-2-minutes).
> Needs a free Datadrew account with your Shopify store connected. **Plan: Free.** Step 1 alone works with no data connection at all.

# Discount break-even

## Step 0: set up the data through the Datadrew MCP

Run this before the method, every time. Never guess what is connected.

1. **Check the connection.** Call `datadrew_setup_status`. If the Datadrew tools are missing, give the install lines at the top of this file and stop.
2. **Pick the store.** One store: use it. Several: ask which one, then pass the same `shop_id` on every call and check `_active_shop` in each result.
3. **Check the platforms this skill needs.** Required: Shopify (`shopify`).
   - Not connected? Say which question needs it in one line, then call `datadrew_setup_link(step="connect_platform", platform=<source_type>, shop_id=...)` and show the link exactly as returned. No store at all: `datadrew_setup_link(step="connect_store")`.
   - Wait for "done", then call `datadrew_setup_status` again. Never say a step worked until the status shows it.
   - `ready: false` means the first sync is still running: Shopify and ad numbers work now, Datadrew analyses (cohorts, creative intelligence) fill in after.
   - Never ask for API keys, passwords or card details in chat. They go on the page the link opens.
   - A required platform the merchant won't connect: switch to "Works without Datadrew" below.
4. **Load Datadrew's playbook** before querying: `datadrew_load_skill("shopify-revenue-review")`, then `datadrew_load_skill("shopifyql-reference")`. Follow its caveats. Load `shopifyql-reference` before writing a ShopifyQL query you haven't used before.
5. **Plan.** Free. Reading the merchant's own connected platforms costs nothing; don't push an upgrade.
6. **Accounts.** Several Meta or Google accounts on one store: list them (`fb_ads_list_ad_accounts`, `google_ads_list_accounts`) and confirm which one. A Google account marked `queryable: false` (closed or no access) can't be read: say so and run without it.

## When to use

- Before approving a sale, a sitewide code or a price cut.
- After a sale, to check whether it paid.

## Data needed

| Data | Source | Through Datadrew |
|---|---|---|
| Gross margin % at full price (or unit cost) | Merchant, or Shopify unit cost | `shopify_run_graphql` |
| Daily units and net sales for the product(s) | Shopify | `shopify_run_shopifyql` |
| Past discount periods and their depth | Shopify discounts / orders | `shopify_run_graphql`, `shopify_run_shopifyql` |
| Ad spend during past discount periods (optional) | Meta, Google | `fb_ads_run_insights`, `google_ads_run_gaql` |

## Method

1. **The break-even formula.** With full-price gross margin *m* and discount *d* (both as fractions):
   - Required unit lift = m ÷ (m − d). Example: m = 0.50, d = 0.20 → 0.50 ÷ 0.30 = **1.67x** the units you'd sell at full price.
   - If d ≥ m, every discounted unit loses money. Say so plainly; no lift fixes it.
   - Add variable costs per order (shipping, payment fees, pick and pack) to cost before computing m if the merchant gives them.
2. **Quick table** for the merchant's margin at 10%, 15%, 20%, 25%, 30%, 40% off.
3. **Historical check.** Find past periods where the same or similar discount ran (from discount codes on orders or from known sale dates). For each:
   - Baseline daily units = average of the 28 days before (excluding any other promo).
   - Discount-period daily units ÷ baseline = **actual lift**.
   - Post-period: units in the 14 days after vs baseline (pull-forward).
4. **Verdict:**
   - Actual lift (net of the post-period dip) ≥ required lift → **paid**.
   - Between 80% and 100% of required → **roughly break-even**; the case rests on new customers acquired (check repeat behaviour if the paid cohort tools are available).
   - Below 80% → **lost gross profit**. Show the gap in currency.
5. **Ads.** If ad spend rose during the discount, include the extra spend as a cost of the promotion.

## Output format

```
Margin used: <m> (<source>) · Variable costs: <included | not given> · Currency

Break-even table:
| Discount | Units needed vs full price | Breaks even if... |

History:
| Period | Discount | Baseline units/day | Promo units/day | Actual lift | Post-period dip | Required lift | Verdict | Gross profit vs baseline |

Recommendation: one paragraph, with the number it rests on.
```

## Guardrails

- **Full-price margin only.** Don't use a margin % computed on already-discounted sales.
- **Mixed baskets.** A sitewide discount also discounts items that would have sold anyway. Note the share of promo-period revenue from products that didn't move vs baseline.
- **Thin history.** If fewer than 2 comparable past promos exist, say the historical check is weak.
- **Read-only.**

## Works without Datadrew

Yes. Step 1 needs only the margin. For the history, export Shopify orders with discount codes and daily sales by product.

---
Drew, Datadrew's AI ads agent, runs on the same data. [app.datadrew.io](https://app.datadrew.io)

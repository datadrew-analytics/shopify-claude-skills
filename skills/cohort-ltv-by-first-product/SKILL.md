---
name: cohort-ltv-by-first-product
description: Shows which first-purchase products bring customers back, with repeat rate and 90-day, 180-day and lifetime revenue per customer by entry product, using Datadrew's computed cohort analytics (paid plan). Use when someone asks "which products bring customers back", "what should I lead my ads with", "LTV by first product", or "which entry product builds the best customers".
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#quickstart).
> Needs a Datadrew account with your Shopify store connected. **Plan: Paid (AI Intelligence or above).** The connection is free; this skill uses computed cohort analytics that need a paid plan.

# Cohort LTV by first product

## When to use

- Choosing which product to lead prospecting ads with.
- Planning bundles, starter kits or post-purchase flows.
- A product sells well but you suspect its buyers never return.

Datadrew's built-in `cohort-ltv-payback` playbook covers this; ask the assistant to load it.

## Data needed

| Data | Through Datadrew |
|---|---|
| Per first product: first-order customers, repeat rate, LTV 90d, 180d, lifetime | `datadrew_cohort_repurchase_rate` (group by product) |
| Monthly cohort LTV curve and blended CAC | `datadrew_cohort_ltv` |
| Gross margin % (for payback on profit) | Ask the merchant |

## Method

1. **Acquisition window:** first orders in the last 12 full months (the dates bound the first order, not later purchases).
2. **Floor:** rank only products with **≥ 50 first-order customers**. List the rest as "too few first-order customers" with counts. State the floor.
3. **Maturity:** only compare 180-day LTV for customers whose first order is at least 180 days old. If the window includes young cohorts, say how many customers are too young for each horizon.
4. **Per product:** first-order customers, repeat rate, LTV 90d, LTV 180d, LTV vs catalogue average (ratio).
5. **Flags:**
   - **Retention builder:** repeat rate and LTV 180d both ≥ 1.25× catalogue average.
   - **One-and-done:** repeat rate ≤ 0.5× catalogue average with ≥ 200 first-order customers.
   - **Bundle effect:** if the product is also sold inside bundles, ask whether bundle orders should count as exposure; standalone-only numbers understate retention.
6. **Payback context (optional):** from `datadrew_cohort_ltv`, the store-level blended CAC per monthly cohort and the month cumulative revenue per customer (× margin if given) passes it. This is store-level, not per product or per campaign.
7. **Recommendations:** which entry products to test as the lead in prospecting, which to pair with a post-purchase flow.

## Output format

```
Shop · First orders <from–to> · Currency · Floor: 50 first-order customers · Payback basis: revenue | gross profit

| First product | First-order customers | Repeat rate | LTV 90d | LTV 180d | vs catalogue | Flag |

Too few first-order customers: <list>
Too young for 180d: <n customers>
Store-level payback (blended CAC): <cohort table, optional>
Recommendations (read-only): 3 max, each with its number.
```

## Guardrails

- **Product-level and cohort LTV only.** Never LTV or CAC per campaign, ad or creative; there is no ad-to-order join.
- **CAC is blended** (all Meta and Google spend ÷ new customers in the month). Say "blended CAC".
- **Revenue is not profit.** Without a margin, call it revenue payback.
- **Young cohorts aren't judged.**
- **Totals may differ slightly from Shopify analytics** (computed from Datadrew's copy of the order history).
- **Read-only.**

## Works without Datadrew

Yes, with work. Export all orders with customer id, date and line items. For each customer take the first order's main product, then sum their revenue at 90 and 180 days. A spreadsheet pivot does the rest.

---
Drew, Datadrew's AI ads agent, runs on the same data. [app.datadrew.io](https://app.datadrew.io)

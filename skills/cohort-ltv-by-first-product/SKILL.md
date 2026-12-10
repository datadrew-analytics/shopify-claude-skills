---
name: cohort-ltv-by-first-product
description: Shows which first-purchase products bring customers back, with repeat rate and 90-day, 180-day and lifetime revenue per customer by entry product, using Datadrew's computed cohort analytics (paid plan). Use when someone asks "which products bring customers back", "what should I lead my ads with", "LTV by first product", or "which entry product builds the best customers". Not for the monthly new vs returning revenue split (use new-vs-returning-by-month).
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#install-in-2-minutes).
> Needs a Datadrew account with your Shopify store connected. **Plan: Paid (AI Intelligence or above).** The connection is free; this skill uses computed cohort analytics that need a paid plan.

# Cohort LTV by first product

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
4. **Load Datadrew's playbook** before querying: `datadrew_load_skill("cohort-ltv-payback")`. Follow its caveats. Load `shopifyql-reference` before writing a ShopifyQL query you haven't used before.
5. **Plan.** This skill uses Datadrew analyses that need the AI Intelligence plan. If a tool comes back with an upgrade message, quote `shops[].prices.ai_intelligence` from `datadrew_setup_status`, and only if the merchant wants it call `datadrew_setup_link(step="checkout", shop_id=...)`. Otherwise use the fallback in this file.
6. **Accounts.** Several Meta or Google accounts on one store: list them (`fb_ads_list_ad_accounts`, `google_ads_list_accounts`) and confirm which one. A Google account marked `queryable: false` (closed or no access) can't be read: say so and run without it.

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

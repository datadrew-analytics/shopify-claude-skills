---
name: new-vs-returning-by-month
description: Shows how much of a Shopify store's revenue, orders and AOV come from new versus returning customers each month, and whether growth is coming from acquisition or from the existing base. Uses Datadrew's computed cohort analytics (paid plan). Use when someone asks "how much revenue is from repeat customers", "are we growing on new customers", or "is retention getting worse". Not for which entry products bring customers back (use cohort-ltv-by-first-product).
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#install-in-2-minutes).
> Needs a Datadrew account with your Shopify store connected. **Plan: Paid (AI Intelligence or above).** The connection is free; this skill uses a computed analysis that needs a paid plan.

# New vs returning by month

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

- Monthly business review.
- Revenue grew but ad spend grew faster, and you want to know who bought.
- Deciding whether the next dollar goes to acquisition or retention.

## Data needed

| Data | Source | Through Datadrew |
|---|---|---|
| New and returning customers, orders, revenue, AOV per month | Datadrew analytics (computed from Shopify orders) | `datadrew_cohort_new_vs_returning` |
| Total ad spend per month (optional) | Meta Ads, Google Ads | `fb_ads_run_insights`, `google_ads_run_gaql` |

Datadrew's `cohort-ltv-payback` playbook covers this analysis. Ask the assistant to load it.

## Method

1. Pull the last 12 full months at month grain. Don't include the current partial month unless asked; if you do, label it "month to date".
2. **Compute shares yourself** from the counts: new revenue share = new revenue ÷ (new + returning revenue). Don't trust pre-computed percentage fields if they come back as 0.
3. For each month report: new customers, returning customers, new revenue, returning revenue, returning share, AOV for each group.
4. **Trend flags:**
   - Returning revenue share moved ≥ 5 points versus the same month last year (or versus the trailing 3-month average if there's no last year).
   - New customers down ≥ 15% month on month while ad spend is flat or up.
   - Returning AOV < new AOV for 3 months running (repeat buyers trading down, often discount-led).
5. **Spend context (optional).** Spend per new customer = total ad spend ÷ new customers. Call it **blended spend per new customer**, never CAC per channel: it includes spend that also brought returning buyers back.

## Output format

```
Shop · 12 months <from–to> · Currency · Source: Datadrew's copy of Shopify order history

| Month | New cust. | Returning cust. | New rev. | Returning rev. | Returning share | AOV new | AOV returning | Blended spend / new cust. |
|---|---|---|---|---|---|---|---|---|

Flags: ...
What it means (3 lines max): ...
```

## Guardrails

- **Definitions.** "Returning" means the customer had an earlier order in the store's history, not "came back via email". State that once.
- **Totals can differ slightly from Shopify analytics** because Datadrew computes from its own copy of the order history. Say which source each number comes from; don't reconcile by hand.
- **Guest checkouts** without an email can't be matched, which inflates "new". Mention it if the store allows guest checkout.
- **Avoid SaaS language.** A customer who hasn't come back in 60 days is not "churned" in e-commerce. Talk about repeat rate and time to second order.
- **Read-only.**

## Works without Datadrew

Yes, with an export. Export all orders with customer email and created date, mark each order as first-for-that-customer or not, and aggregate by month. Slower, but the method is the same.

---
Drew, Datadrew's AI ads agent, runs on the same data. [app.datadrew.io](https://app.datadrew.io)

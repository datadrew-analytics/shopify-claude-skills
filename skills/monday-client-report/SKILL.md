---
name: monday-client-report
description: Writes the weekly client review for a Shopify brand (last week vs the week before) from the client's own store, Meta, Google and email data, with top campaigns, top creatives, what changed and three next steps, in a format an agency can send. Use when someone asks "write the Monday report for <client>", "weekly client review", "week-over-week performance summary", or "client update email".
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#quickstart).
> Needs a free Datadrew account with the client's Shopify store connected. **Plan: Free**, richer on paid (new vs returning split and creative verdicts).

# Monday client report

## When to use

Every Monday, per client. Pairs with `agency-morning-check`: the morning check says which client needs attention, this writes the update.

## Data needed

| Data | Through Datadrew |
|---|---|
| Net sales, orders, AOV, discounts, by day | `shopify_run_shopifyql` |
| Top products by net sales | `shopify_run_shopifyql` |
| Meta campaign and ad performance | `fb_ads_run_insights` |
| Google campaign performance | `google_ads_run_gaql` |
| Klaviyo campaigns and flows (if connected) | `klaviyo_query_v1` |
| Sessions and conversion by channel (if GA4 connected) | `ga_run_report` |
| New vs returning (paid) | `datadrew_cohort_new_vs_returning` |
| Creative verdicts (paid) | `fb_ads_get_creative_performance` |

## Method

1. **Windows:** last full week (Monday to Sunday in the store's timezone) vs the week before. Add the same week last year if the client has it and it's useful (sale periods).
2. **Topline:** net sales, orders, AOV, total ad spend, MER (net sales ÷ total ad spend), each with WoW change.
3. **By platform:** spend, purchases, platform ROAS, CPA, CPM, CTR per platform, WoW.
4. **Top 5 campaigns** by spend with WoW ROAS change. **Top 5 ads** by spend; on paid, add the creative verdict; on free, add CTR vs the ad's own prior week and frequency.
5. **Products:** top 5 by net sales, and any top-10 product with < 14 days of stock.
6. **Email:** Klaviyo-attributed revenue from campaigns and flows, WoW.
7. **What changed:** the 3 biggest WoW movements (by absolute currency impact), each with a one-line likely cause backed by a number (e.g. "Meta CPM +28% while CTR flat: auction cost, not creative").
8. **Three next steps.** Concrete, owned, read-only recommendations. Each must point to a number above.

## Output format

```
<Client> · Week of <date> vs <date> · Currency

Summary (3 sentences a founder will read).

Topline       | Metric | This week | Last week | Change |
Platforms     | Platform | Spend | Purchases | ROAS | CPA | Change |
Campaigns     | ...
Ads           | ...
Products      | ...
Email         | ...

What changed: 3 bullets.
Next steps: 3 numbered items, each with owner and the number it rests on.
Data notes: attribution settings, anything not connected, anything incomplete.
```

## Guardrails

- **Platform ROAS ≠ store revenue.** Show MER from Shopify next to platform ROAS; never sum platforms' attributed revenue.
- **No per-ad LTV or CAC.**
- **Don't name other clients or compare clients** in a client-facing report.
- **Last 1 to 3 days are incomplete** for ad conversions. Note it if the week ends yesterday.
- **Read-only.**

## Works without Datadrew

Yes. Weekly exports from Shopify, Meta, Google and Klaviyo for both weeks, pasted into one chat. It is the manual version of the same report.

---
Drew, Datadrew's AI ads agent, runs on the same data. [app.datadrew.io](https://app.datadrew.io)

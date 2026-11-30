---
name: agency-morning-check
description: One morning scan across every client store an agency has connected, flagging yesterday's spend spikes, revenue drops, ROAS falls, stockouts on advertised products and tracking breaks, ranked so the team knows which client to open first. Use when someone asks "anything on fire across my clients", "which clients had a spend spike or revenue drop yesterday", "agency morning check", or "client health scan".
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#quickstart).
> Needs a free Datadrew account with each client's Shopify store connected in the same workspace. One sign-in reaches every store; each store's data stays separate. **Plan: Free.**

# Agency morning check

## When to use

Every weekday morning, before the team opens Ads Manager. It takes one prompt instead of one login per client.

## Data needed

| Data | Through Datadrew |
|---|---|
| List of client stores | `datadrew_list_shops` |
| Which platforms each store has connected | `datadrew_get_shop_integrations`, `datadrew_capabilities` |
| Yesterday and trailing daily net sales and orders | `shopify_run_shopifyql` (per shop) |
| Yesterday and trailing daily spend, purchases, ROAS | `fb_ads_run_insights`, `google_ads_run_gaql` (per shop) |
| Pixel last-fire time | `fb_ads_get_pixels` |
| Stock on top advertised products | `shopify_get_inventory_levels` |

## Method

1. **List shops.** Pass `shop_id` explicitly on every call and confirm the active shop in each response. Never mix two clients' numbers in one call.
2. **Baseline per shop:** the same weekday average of the previous 4 weeks (e.g. last 4 Mondays for a Monday). Fall back to the trailing 7-day average if a shop has < 4 weeks of data.
3. **Flags** (yesterday vs baseline):
   - **Spend spike:** spend ≥ 1.5× baseline.
   - **Spend stall:** spend ≤ 0.5× baseline on an account that normally spends (budget hit, card failed, ads disapproved).
   - **Revenue drop:** Shopify net sales ≤ 0.7× baseline.
   - **ROAS fall:** platform ROAS ≤ 0.7× its baseline, with ≥ 10 purchases in the baseline days (else skip).
   - **Tracking:** Meta pixel last fired > 24 hours ago while the account spent.
   - **Stockout on spend:** a top-10 product by spend has available ≤ 0.
   - **Not connected:** a platform the client uses returns "not connected". List it once; don't treat as an error.
4. **Ads or site?** For each revenue drop, look at delivery (CPM, CTR) next to Shopify orders. Delivery flat and orders down points at the site or demand, not the ads. Say which it looks like; don't diagnose further in this skill.
5. **Rank** clients: tracking > stockout on spend > revenue drop > spend spike or stall > ROAS fall. Within a level, by yesterday's spend.

## Output format

```
Morning check · <date> · <n> stores scanned · Baselines: same weekday, last 4 weeks

| # | Client | Flag | Yesterday | Baseline | Change | Looks like (ads / site / tracking / stock) |

All clear: <list of clients with no flags>
Not connected: <client: platform>
```

Keep it to one screen. Detail goes in the per-client follow-up (`monday-client-report` or `meta-account-audit`).

## Guardrails

- **Yesterday is incomplete for ad conversions** (attribution lag, especially iOS). A one-day ROAS fall is a "watch", not a verdict.
- **Timezones differ by client.** Use each store's and each ad account's own timezone and say so if they differ.
- **Currency per client.** Don't convert or sum across clients.
- **Daily, not real-time.** This is a once-a-day read of the previous day.
- **Read-only.**

## Works without Datadrew

Not practically. Without a multi-store connection you need one export per client per platform every morning.

---
Drew, Datadrew's AI ads agent, runs on the same data and sends a daily brief. [app.datadrew.io](https://app.datadrew.io)

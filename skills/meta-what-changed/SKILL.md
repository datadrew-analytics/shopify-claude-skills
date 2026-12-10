---
name: meta-what-changed
description: Finds out why Meta performance moved on a given day by checking the store side (Shopify sales, stock-outs, site conversion) and the ad side (tracking, automated rules, change history) on one timeline, before anyone blames a budget edit. Use when someone asks "why did my ROAS drop", "what changed in my Meta account", "did someone touch the budgets", "sales fell since Tuesday", or "is it the ads or the store". Not for a full account review (use meta-account-audit) or a scan across many client stores (use agency-morning-check).
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#install-in-2-minutes).
> Needs a free Datadrew account with Shopify and Meta Ads connected. **Plan: Free.**

# What changed: Meta and the store on one timeline

## Step 0: set up the data through the Datadrew MCP

Run this before the method, every time. Never guess what is connected.

1. **Check the connection.** Call `datadrew_setup_status`. If the Datadrew tools are missing, give the install lines at the top of this file and stop.
2. **Pick the store.** One store: use it. Several: ask which one, then pass the same `shop_id` on every call and check `_active_shop` in each result.
3. **Check the platforms this skill needs.** Required: Meta Ads (`facebook-marketing`), Shopify (`shopify`).
   - Not connected? Say which question needs it in one line, then call `datadrew_setup_link(step="connect_platform", platform=<source_type>, shop_id=...)` and show the link exactly as returned. No store at all: `datadrew_setup_link(step="connect_store")`.
   - Wait for "done", then call `datadrew_setup_status` again. Never say a step worked until the status shows it.
   - `ready: false` means the first sync is still running: Shopify and ad numbers work now, Datadrew analyses (cohorts, creative intelligence) fill in after.
   - Never ask for API keys, passwords or card details in chat. They go on the page the link opens.
   - A required platform the merchant won't connect: switch to "Works without Datadrew" below.
4. **Load Datadrew's playbook** before querying: `datadrew_load_skill("meta-change-forensics")`, then `datadrew_load_skill("inventory-stockout-risk")`. Follow its caveats. Load `shopifyql-reference` before writing a ShopifyQL query you haven't used before.
5. **Plan.** Free. Reading the merchant's own connected platforms costs nothing; don't push an upgrade.
6. **Accounts.** Several Meta or Google accounts on one store: list them (`fb_ads_list_ad_accounts`, `google_ads_list_accounts`) and confirm which one. A Google account marked `queryable: false` (closed or no access) can't be read: say so and run without it.

## When to use

- Meta ROAS or purchases dropped and nobody knows why.
- Spend jumped or stopped overnight.
- A client asks "what happened on <date>".

Ads-only tools can only look at the ad account. Half the real causes sit in the store: the hero product sold out, a price changed, the site stopped converting. This skill checks both sides, store first.

## Data needed

| Data | Source | Through Datadrew |
|---|---|---|
| Daily net sales, orders, sessions, conversion rate | Shopify | `shopify_run_shopifyql` (`sales` and `sessions`) |
| Stock on the top sellers | Shopify | `shopify_get_inventory_levels` |
| Daily spend, CPM, CTR, purchases, ROAS per campaign | Meta | `fb_ads_run_insights` (`time_increment="1"`) |
| Pixel last fired, Purchase event volume | Meta | `fb_ads_get_pixels`, `fb_ads_get_pixel_stats` |
| Automated rules | Meta | `fb_ads_list_automated_rules` |
| Change history with old → new values | Meta | `fb_ads_graph_read` on `act_<id>/activities` |

## Method

1. **Find the break day.** Daily series for 28 days around the incident. The break is the first day a metric leaves the band of the 7 days before it by more than 25%. Compare with the same weekday in earlier weeks before calling it an incident.
2. **Is it the last 72 hours only?** Then Meta's reporting may still be filling in (iOS lag). Label it provisional and re-check in 3 days. Don't hunt for a cause yet.
3. **Store side first:**
   - **Shopify sales fell too, same day?** The store moved, not only the ads. Check sessions: sessions flat and conversion rate down = a site or offer problem (price, checkout, shipping, a broken page). Sessions down = traffic, carry on with the ad side.
   - **Stock:** did any product with > 10% of the last 28 days' sales hit 0 available within 2 days of the break? If yes, that's a candidate cause. Catalog ads keep serving sold-out products if the catalog doesn't sync.
   - **Shopify fine, Meta purchases down?** Probably tracking, go to step 4.
4. **Tracking:** pixel `last_fired_time` and daily Purchase events. Meta purchases at 0 while Shopify still takes orders = a tracking break until proven otherwise.
5. **Automated rules:** any active rule that pauses, unpauses or changes budgets or bids on the affected campaign, with a schedule that fits the break day.
6. **Human changes:** activities for the break window plus 7 days before, paginated to the end. Parse `extra_data` for old → new budget, bid and status values.
7. **Match and label each candidate cause:** Confirmed (right day, right object, right direction), Probable (strong match, one alternative), Possible (several things changed that day: list them all), Unknown (nothing lines up: say so).

## Output format

```
Shop · Meta account · Timezone · Incident window · Break day: <date> (<metric> <before> → <after>)

Store side:   Sales <same/down x%> · Sessions <..> · Conv. rate <..> · Stock-outs near break: <list or none>
Tracking:     Pixel last fired <..> · Purchase events <..>
Rules:        <rule name + action, or none>

| Date | Who (as Meta reports it) | Object | Change (old → new) | What moved that day |

Verdict: <cause> — <Confirmed/Probable/Possible/Unknown>
Next steps (for a human to apply): 1. ... 2. ...
```

## Guardrails

- **Store and tracking before people.** A sold-out hero product or a dead pixel looks exactly like "someone broke the campaign".
- **Day-level only.** Daily data can't show that a 2pm edit caused a 3pm dip.
- **Old values only from `extra_data`.** If Meta didn't return the old budget, say it's unknown.
- **Actor names exactly as Meta returns them.** Never guess who an id is.
- **No attribution verdicts.** Meta and Shopify count purchases differently; a gap between them is normal. Only a sudden change in the gap is a signal.
- **Read-only.** Recommend reverting or fixing; the merchant does it in Ads Manager or Shopify.

## Works without Datadrew

Partly. Export Shopify's daily sales and sessions report, Ads Manager at campaign level by day, and the account's Activity History (Ads Manager → Account overview → Activity history) for the same window. Stock history is the hard part: Shopify exports only today's stock, so you can't see when a product hit zero.

---
Drew, Datadrew's AI ads agent, runs on the same data and flags these breaks in its daily brief. [app.datadrew.io](https://app.datadrew.io)

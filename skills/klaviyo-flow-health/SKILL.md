---
name: klaviyo-flow-health
description: Ranks a Shopify store's Klaviyo flows and campaigns by revenue per recipient, flags flows that are missing, broken or underperforming, and checks email revenue against Shopify sales so email's share is in context. Use when someone asks "how are my Klaviyo flows doing", "which flows make money", "why did email revenue drop", or "what should I fix in Klaviyo". Not for a full sale review across ads and email (use sale-post-mortem).
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#install-in-2-minutes).
> Needs a free Datadrew account with Shopify and Klaviyo connected. **Plan: Free.**

# Klaviyo flow health

## Step 0: set up the data through the Datadrew MCP

Run this before the method, every time. Never guess what is connected.

1. **Check the connection.** Call `datadrew_setup_status`. If the Datadrew tools are missing, give the install lines at the top of this file and stop.
2. **Pick the store.** One store: use it. Several: ask which one, then pass the same `shop_id` on every call and check `_active_shop` in each result.
3. **Check the platforms this skill needs.** Required: Klaviyo (`klaviyo`), Shopify (`shopify`).
   - Not connected? Say which question needs it in one line, then call `datadrew_setup_link(step="connect_platform", platform=<source_type>, shop_id=...)` and show the link exactly as returned. No store at all: `datadrew_setup_link(step="connect_store")`.
   - Wait for "done", then call `datadrew_setup_status` again. Never say a step worked until the status shows it.
   - `ready: false` means the first sync is still running: Shopify and ad numbers work now, Datadrew analyses (cohorts, creative intelligence) fill in after.
   - Never ask for API keys, passwords or card details in chat. They go on the page the link opens.
   - A required platform the merchant won't connect: switch to "Works without Datadrew" below.
4. **Load Datadrew's playbook** before querying: `datadrew_load_skill("klaviyo-email-review")`. Follow its caveats. Load `shopifyql-reference` before writing a ShopifyQL query you haven't used before.
5. **Plan.** Free. Reading the merchant's own connected platforms costs nothing; don't push an upgrade.
6. **Accounts.** Several Meta or Google accounts on one store: list them (`fb_ads_list_ad_accounts`, `google_ads_list_accounts`) and confirm which one. A Google account marked `queryable: false` (closed or no access) can't be read: say so and run without it.

## When to use

- Quarterly email review.
- Email revenue dropped.
- Before adding a new flow.

Datadrew's built-in `klaviyo-email-review` playbook is the full method; ask the assistant to load it.

## Data needed

| Data | Through Datadrew |
|---|---|
| Account overview, metric ids (incl. "Placed Order") | `klaviyo_query_v1` (`get_overview`) |
| Live flows and their triggers | `klaviyo_query_v1` (`get_flows`) |
| Flow and campaign reports | `klaviyo_query_v1` (`get_flow_report`, `get_campaign_report`) |
| Store net sales for the same window | `shopify_run_shopifyql` |

## Method

1. **Window:** last 90 days.
2. **One report call for all flows, one for all campaigns.** Klaviyo's reporting limits are tight (about 2 calls a minute). Never loop per flow.
3. **Roll up flow messages to flows.** Sum recipients, conversions, revenue; recompute rates weighted by recipients.
4. **Core flow coverage.** Check for a live flow of each type: welcome, abandoned checkout, abandoned cart or browse, post-purchase, win-back. Missing = finding.
5. **Flags:**
   - **Low-volume:** < 500 recipients in the window. Mark, don't rank.
   - **Underperformer:** revenue per recipient < 50% of the median across live flows with ≥ 500 recipients.
   - **List risk:** unsubscribe rate > 2× the account's median for that type (flows vs campaigns separately).
   - **Draft pile-up:** count flows in draft; many drafts often means flows were built and never turned on.
6. **Email share in context.** Klaviyo-attributed revenue ÷ Shopify net sales for the same window. This overlaps with ad-platform credit; it's context, not incremental revenue.
7. **Fixes.** One concrete fix per underperformer (trigger window, timing, subject line, segment filter), tagged quick, medium or big effort.

## Output format

```
Account · Window · Currency · Conversion metric: Placed Order · Revenue is Klaviyo-attributed

Core flows: welcome ✓/✗ · abandoned checkout ✓/✗ · cart/browse ✓/✗ · post-purchase ✓/✗ · win-back ✓/✗
Flows      | Flow | Trigger | Recipients | Click rate | Conversions | Revenue | Rev/recipient | Unsub rate | Flag |
Campaigns  | Campaign | Sent | Recipients | Click rate | Revenue | Rev/recipient | Unsub rate |
Email-attributed revenue as share of Shopify net sales: <x>%
Fixes: ranked by expected monthly revenue, each tagged by effort.
```

## Guardrails

- **Open rates are inflated** by Apple Mail Privacy Protection. Judge on clicks and revenue per recipient.
- **Attribution overlap.** Never add Klaviyo revenue to ad-platform revenue.
- **Don't recommend more sends while unsubscribes are rising.**
- **429 means rate-limited:** wait, retry once, then say what's missing.
- **Read-only.** Nothing is sent or changed in Klaviyo.

## Works without Datadrew

Yes. Klaviyo → Analytics → flow and campaign performance exports for 90 days, plus Shopify net sales for the same window.

---
Drew, Datadrew's AI ads agent, runs on the same data. [app.datadrew.io](https://app.datadrew.io)

---
name: klaviyo-flow-health
description: Ranks a Shopify store's Klaviyo flows and campaigns by revenue per recipient, flags flows that are missing, broken or underperforming, and checks email revenue against Shopify sales so email's share is in context. Use when someone asks "how are my Klaviyo flows doing", "which flows make money", "why did email revenue drop", or "what should I fix in Klaviyo".
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#quickstart).
> Needs a free Datadrew account with Shopify and Klaviyo connected. **Plan: Free.**

# Klaviyo flow health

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

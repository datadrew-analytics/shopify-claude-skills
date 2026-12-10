---
name: google-search-term-waste
description: Quantifies wasted Google Ads search-term spend as a share of the account's own Search spend and produces a safe negative-keyword list that is cross-checked so no negative blocks a converting query. Use when someone asks "which search terms waste money", "recommend negative keywords", "clean up my search terms", or "where is Google Ads budget leaking". Not for Performance Max or Shopping product-level spend (use pmax-product-leak).
---

> **Install the data connection** (free to connect, read-only, about 2 minutes)
> Claude Code: `claude mcp add --transport http datadrew https://mcp.datadrew.io`
> Claude web or desktop: Settings → Connectors → Add custom connector → URL `https://mcp.datadrew.io`. ChatGPT (Pro, Business, Enterprise), Cursor and others: see the [quickstart](../../README.md#install-in-2-minutes).
> Needs a free Datadrew account with Google Ads connected. **Plan: Free.**

# Google search-term waste

## Step 0: set up the data through the Datadrew MCP

Run this before the method, every time. Never guess what is connected.

1. **Check the connection.** Call `datadrew_setup_status`. If the Datadrew tools are missing, give the install lines at the top of this file and stop.
2. **Pick the store.** One store: use it. Several: ask which one, then pass the same `shop_id` on every call and check `_active_shop` in each result.
3. **Check the platforms this skill needs.** Required: Google Ads (`google-ads`). Optional (the answer gets better, the skill still runs): Shopify (`shopify`).
   - Not connected? Say which question needs it in one line, then call `datadrew_setup_link(step="connect_platform", platform=<source_type>, shop_id=...)` and show the link exactly as returned. No store at all: `datadrew_setup_link(step="connect_store")`.
   - Wait for "done", then call `datadrew_setup_status` again. Never say a step worked until the status shows it.
   - `ready: false` means the first sync is still running: Shopify and ad numbers work now, Datadrew analyses (cohorts, creative intelligence) fill in after.
   - Never ask for API keys, passwords or card details in chat. They go on the page the link opens.
   - A required platform the merchant won't connect: switch to "Works without Datadrew" below.
4. **Load Datadrew's playbook** before querying: `datadrew_load_skill("gads-search-term-waste")`. Follow its caveats. Load `shopifyql-reference` before writing a ShopifyQL query you haven't used before.
5. **Plan.** Free. Reading the merchant's own connected platforms costs nothing; don't push an upgrade.
6. **Accounts.** Several Meta or Google accounts on one store: list them (`fb_ads_list_ad_accounts`, `google_ads_list_accounts`) and confirm which one. A Google account marked `queryable: false` (closed or no access) can't be read: say so and run without it.

## When to use

- Monthly Google Ads hygiene.
- After an audit flags search-term waste.
- Before adding a broad-match keyword.

Datadrew's built-in `gads-search-term-waste` playbook is the full method; ask the assistant to load it.

## Data needed

| Data | Through Datadrew |
|---|---|
| Total Search spend, 30 days | `google_ads_run_gaql` (`campaign`, channel = SEARCH) |
| Search terms with status, cost, clicks, conversions, value | `google_ads_run_gaql` (`search_term_view`) |
| Account currency | `google_ads_run_gaql` (`customer.currency_code`) |
| Shopify orders (optional sanity check on conversion counts) | `shopify_run_shopifyql` |

## Method

1. **Denominator:** total Search spend for the last 30 days (cost micros ÷ 1,000,000).
2. **Pull the top 500 terms by cost.** Report coverage = pulled-term spend ÷ total Search spend.
3. **Converting set:** every term with conversions > 0. Never sample or truncate this list.
4. **Waste candidates:** conversions = 0 and cost > the account's own 30-day cost per conversion. If the account has no conversions, stop: check tracking first.
5. **Theme them:** competitor names, free/cheap/DIY, jobs, informational "how to", wrong product, wrong geography. Total each theme in currency and as % of Search spend.
6. **Safety cross-check.** For each candidate negative, test it against every converting term by match type: exact blocks only that query; phrase blocks any query containing the sequence; broad blocks any query containing all the words. If it would block a converter, narrow it (usually to exact negatives on the losing queries) or drop it.
7. **Status.** Skip terms already excluded. Terms with status ADDED are keywords; waste there is a bid/keyword decision, listed separately.
8. **Freshness.** Terms whose spend is mostly in the last 7 days are "too fresh to condemn".
9. **Shopify sanity check (optional).** If Google conversions in the window are > Shopify orders, the primary conversion action is probably inflated (page views or add-to-carts as primary). Fix that before trusting any negative.

## Output format

```
Account · Currency · Window · Coverage: <x>% of Search spend examined

Waste summary: <amount> (<y>% of Search spend) across <n> zero-conversion terms above the floor of <cost per conversion>.

| Theme | Terms | Wasted spend | % of Search spend | Example queries (verbatim) |
| Negative | Match type | Level (ad group / campaign / shared list) | Blocks | Cross-check result |

Deliberately NOT recommended: <candidate> → would block converting term "<term>" (<n> conversions)
Too fresh to judge: <list>
```

## Guardrails

- **Never recommend a negative that matches a converting term.**
- **Low volume is noise.** Two clicks and no conversion proves nothing.
- **No external "typical waste %" benchmarks.** Severity is only vs this account's Search spend.
- **Report queries verbatim.**
- **Read-only.** The merchant adds negatives in Google Ads.

## Works without Datadrew

Yes. Google Ads → Insights and reports → Search terms, last 30 days, all columns, plus a campaign report for total Search spend. Paste both and run the same method.

---
Drew, Datadrew's AI ads agent, runs on the same data. [app.datadrew.io](https://app.datadrew.io)

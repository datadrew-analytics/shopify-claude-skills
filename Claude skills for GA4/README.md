# Claude skills for GA4

Google Analytics 4 for Shopify: whether to trust it, and which pages convert. Free, MIT licensed, built by [Datadrew](https://datadrew.io/mcp/?utm_source=github&utm_content=shopify-claude-skills).

| Skill | What it does |
|---|---|
| [ga4-tracking-health](../skills/ga4-tracking-health/SKILL.md) | Checks whether GA4 is tracking a Shopify store's sales properly by comparing GA4 purchases and revenue with Shopify orders day by day, checking which key events are set, and measuring unassigned and direct traffic, so channel reports can be trusted before anyone moves ad budget on them. |
| [ga4-landing-page-conversion](../skills/ga4-landing-page-conversion/SKILL.md) | Ranks a Shopify store's landing pages by sessions, conversion rate and revenue per session from GA4, split by channel, and flags paid-traffic pages that convert below the site's own average, so ad budget stops landing on weak pages. |

**Install:** connect the free, read-only Datadrew MCP (`claude mcp add --transport http datadrew https://mcp.datadrew.io`), then install the skills. See the [main README](../README.md#install-in-2-minutes) for the plugin install, Claude web/desktop, ChatGPT and Cursor.

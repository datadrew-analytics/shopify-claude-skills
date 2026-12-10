# Claude skills for Klaviyo

Email flows and campaigns, with email revenue checked against Shopify sales. Free, MIT licensed, built by [Datadrew](https://datadrew.io/mcp/?utm_source=github&utm_content=shopify-claude-skills).

| Skill | What it does |
|---|---|
| [klaviyo-flow-health](../skills/klaviyo-flow-health/SKILL.md) | Ranks a Shopify store's Klaviyo flows and campaigns by revenue per recipient, flags flows that are missing, broken or underperforming, and checks email revenue against Shopify sales so email's share is in context. |
| [sale-post-mortem](../skills/sale-post-mortem/SKILL.md) | Post-mortem for a Shopify sale or promo period (BFCM, a festive sale, a flash sale) that compares the sale window with a clean baseline across Shopify revenue, discounting, products, ad spend and email, and separates real lift from pulled-forward demand. |

**Install:** connect the free, read-only Datadrew MCP (`claude mcp add --transport http datadrew https://mcp.datadrew.io`), then install the skills. See the [main README](../README.md#install-in-2-minutes) for the plugin install, Claude web/desktop, ChatGPT and Cursor.

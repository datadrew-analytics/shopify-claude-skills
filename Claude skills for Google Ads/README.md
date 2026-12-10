# Claude skills for Google Ads

Search, Shopping and Performance Max, checked against Shopify stock and margin. Free, MIT licensed, built by [Datadrew](https://datadrew.io/mcp/?utm_source=github&utm_content=shopify-claude-skills).

| Skill | What it does |
|---|---|
| [google-search-term-waste](../skills/google-search-term-waste/SKILL.md) | Quantifies wasted Google Ads search-term spend as a share of the account's own Search spend and produces a safe negative-keyword list that is cross-checked so no negative blocks a converting query. |
| [pmax-product-leak](../skills/pmax-product-leak/SKILL.md) | Finds where Google Performance Max (and Standard Shopping) spend leaks at product level, joining Google's per-product spend and conversions to Shopify stock and margin, so it catches zero-conversion products, out-of-stock products and low-margin products that PMax keeps funding. |
| [out-of-stock-ad-spend](../skills/out-of-stock-ad-spend/SKILL.md) | Finds Meta and Google ad spend that is still pointing at Shopify products that are out of stock or about to run out, by joining live inventory to product-level ad spend. |
| [profit-roas-by-product](../skills/profit-roas-by-product/SKILL.md) | Ranks Shopify products by profit after ad spend instead of by ROAS, using product-level Meta and Google spend, Shopify net sales and the product's unit cost or margin. |

**Install:** connect the free, read-only Datadrew MCP (`claude mcp add --transport http datadrew https://mcp.datadrew.io`), then install the skills. See the [main README](../README.md#install-in-2-minutes) for the plugin install, Claude web/desktop, ChatGPT and Cursor.

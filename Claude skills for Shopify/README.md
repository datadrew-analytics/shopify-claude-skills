# Claude skills for Shopify

Skills that read your Shopify store: orders, inventory, products, discounts, cohorts. Free, MIT licensed, built by [Datadrew](https://datadrew.io/mcp/?utm_source=github&utm_content=shopify-claude-skills).

| Skill | What it does |
|---|---|
| [out-of-stock-ad-spend](../skills/out-of-stock-ad-spend/SKILL.md) | Finds Meta and Google ad spend that is still pointing at Shopify products that are out of stock or about to run out, by joining live inventory to product-level ad spend. |
| [profit-roas-by-product](../skills/profit-roas-by-product/SKILL.md) | Ranks Shopify products by profit after ad spend instead of by ROAS, using product-level Meta and Google spend, Shopify net sales and the product's unit cost or margin. |
| [hero-dormant-products](../skills/hero-dormant-products/SKILL.md) | Splits a Shopify catalogue into heroes, rising products, dormant products and "organic winners with no ads" by comparing each product's sales trend with the ad spend behind it. |
| [discount-break-even](../skills/discount-break-even/SKILL.md) | Works out how many extra orders a Shopify discount needs to break even on gross profit, then checks the store's own history to see whether past discounts actually delivered that lift. |
| [sale-post-mortem](../skills/sale-post-mortem/SKILL.md) | Post-mortem for a Shopify sale or promo period (BFCM, a festive sale, a flash sale) that compares the sale window with a clean baseline across Shopify revenue, discounting, products, ad spend and email, and separates real lift from pulled-forward demand. |
| [new-vs-returning-by-month](../skills/new-vs-returning-by-month/SKILL.md) | Shows how much of a Shopify store's revenue, orders and AOV come from new versus returning customers each month, and whether growth is coming from acquisition or from the existing base. |
| [cohort-ltv-by-first-product](../skills/cohort-ltv-by-first-product/SKILL.md) | Shows which first-purchase products bring customers back, with repeat rate and 90-day, 180-day and lifetime revenue per customer by entry product, using Datadrew's computed cohort analytics (paid plan). |

**Install:** connect the free, read-only Datadrew MCP (`claude mcp add --transport http datadrew https://mcp.datadrew.io`), then install the skills. See the [main README](../README.md#install-in-2-minutes) for the plugin install, Claude web/desktop, ChatGPT and Cursor.

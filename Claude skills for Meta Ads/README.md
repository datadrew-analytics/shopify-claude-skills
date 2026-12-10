# Claude skills for Meta Ads

Facebook and Instagram ads, checked against Shopify orders and stock. Free, MIT licensed, built by [Datadrew](https://datadrew.io/mcp/?utm_source=github&utm_content=shopify-claude-skills).

| Skill | What it does |
|---|---|
| [meta-account-audit](../skills/meta-account-audit/SKILL.md) | Evidence-ranked audit of a Meta (Facebook and Instagram) ad account for a Shopify store, checking tracking first, then performance against the account's own 90-day baseline, wasted objectives, breakdowns and structure, and cross-checking Meta's purchases against Shopify orders. |
| [meta-creative-fatigue](../skills/meta-creative-fatigue/SKILL.md) | Grades Meta ads as scale, healthy, fatiguing, dead or still testing using Datadrew's creative intelligence (paid plan), with a sufficiency floor so thin-data ads are never ranked, and turns the result into kill / scale / iterate lists and 1 to 3 creative briefs. |
| [meta-what-changed](../skills/meta-what-changed/SKILL.md) | Finds out why Meta performance moved on a given day by checking the store side (Shopify sales, stock-outs, site conversion) and the ad side (tracking, automated rules, change history) on one timeline, before anyone blames a budget edit. |
| [out-of-stock-ad-spend](../skills/out-of-stock-ad-spend/SKILL.md) | Finds Meta and Google ad spend that is still pointing at Shopify products that are out of stock or about to run out, by joining live inventory to product-level ad spend. |
| [profit-roas-by-product](../skills/profit-roas-by-product/SKILL.md) | Ranks Shopify products by profit after ad spend instead of by ROAS, using product-level Meta and Google spend, Shopify net sales and the product's unit cost or margin. |

**Install:** connect the free, read-only Datadrew MCP (`claude mcp add --transport http datadrew https://mcp.datadrew.io`), then install the skills. See the [main README](../README.md#install-in-2-minutes) for the plugin install, Claude web/desktop, ChatGPT and Cursor.

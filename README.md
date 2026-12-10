# Shopify Claude Skills: 17 free Claude skills that read your store and your ads together

[![Shopify Claude Skills by Datadrew](banner.png)](https://datadrew.io/mcp/?utm_source=github&utm_content=shopify-claude-skills)

Free, read-only connection to Shopify, Meta Ads, Google Ads, GA4 and Klaviyo. No API keys, no developer token, nothing that can change your store or ads.

**[Connect Datadrew free →](https://datadrew.io/mcp/?utm_source=github&utm_content=shopify-claude-skills)**

Most "Claude for ads" skills read one ad account. The questions Shopify teams actually ask (am I advertising products I can't ship, which products make money after ads, did the sale pay, which client is on fire this morning) need Shopify orders, inventory and products next to Meta, Google, GA4 and Klaviyo. These 17 Claude skills (for Claude Code, Claude Desktop and claude.ai, and usable in ChatGPT and Cursor) are written for that join. Every skill is a plain `SKILL.md` you can read, fork and change, and every skill says honestly whether it runs on CSV exports without any connector. Built by [Datadrew](https://datadrew.io/?utm_source=github&utm_content=shopify-claude-skills).

## How every skill is built

Each `SKILL.md` follows [the skill standard](SKILL-STANDARD.md):

1. **When, and when not.** The description names the requests it's for and the neighbouring skill it's not for, so 17 installed skills don't compete.
2. **Step 0: set up the data.** The skill checks what's connected and, if a platform is missing, gives a one-time connect link in the chat. It never guesses and never asks for keys.
3. **Written thresholds.** Spend floors, sample minimums and verdict bands are in the file, compared with your own account's history, never memorised industry benchmarks.
4. **Fixed output.** Named tables and a closed set of verdicts.
5. **Read-only.** Every skill recommends. None of them changes a store or an ad account.

## Install in 2 minutes

**1. Connect the Datadrew MCP** (free on every plan, read-only, gives Claude your live Shopify, Meta Ads, Google Ads, GA4 and Klaviyo data: 60+ tools across 15 platforms):

```
claude mcp add --transport http datadrew https://mcp.datadrew.io
```

| Client | Setup |
|---|---|
| **Claude (web or desktop)** | Settings → Connectors → Add custom connector → name it `Datadrew`, URL `https://mcp.datadrew.io` → Connect, sign in, pick a store |
| **ChatGPT** (Pro, Business and Enterprise plans) | Settings → Connectors → add a custom connector with the URL `https://mcp.datadrew.io` → sign in → turn it on in the chat's tool menu |
| **Cursor** (and Windsurf, VS Code, other MCP clients) | Add an MCP server with the URL `https://mcp.datadrew.io` over streamable HTTP. The client signs in through your browser |

You need a free Datadrew account at [app.datadrew.io](https://app.datadrew.io/?utm_source=github&utm_content=shopify-claude-skills) with your Shopify store connected. Access can be revoked at any time from the app. [Connection guide](https://help.datadrew.io/en/articles/14701074-connecting-datadrew-to-claude-chatgpt-and-other-ai-assistants) · [security and data access](https://help.datadrew.io/en/articles/14701083-about-the-datadrew-mcp-connection-security-data-access-and-revocation).

**2. Install the skills** as a Claude Code plugin (the Datadrew connector comes bundled):

```
claude plugin marketplace add datadrew-analytics/shopify-claude-skills
claude plugin install datadrew-shopify-skills@datadrew
```

Or copy them by hand:

```bash
git clone https://github.com/datadrew-analytics/shopify-claude-skills && ./shopify-claude-skills/install.sh
```

Or download everything: [shopify-claude-skills.zip](shopify-claude-skills.zip). In Claude web or desktop, upload a skill folder as a zip under Settings → Capabilities → Skills. In ChatGPT or Cursor, paste a `SKILL.md` into a project's instructions, a custom GPT or a Cursor rule.

**3. Ask:** "run the out-of-stock ad spend check for the last 7 days", "which products make money after ad spend", "across all my client stores, which ones had a spend spike or a revenue drop yesterday".

Every skill starts with **Step 0**: the assistant calls `datadrew_setup_status`, checks the platforms that skill needs, gives a connect link (`datadrew_setup_link`) for anything missing, and loads Datadrew's own playbook (`datadrew_load_skill`) before it queries anything. A brand-new account can go from "run the out-of-stock check" to a connected store and an answer in one conversation.

**Browse by area:** [Shopify](Claude%20skills%20for%20Shopify/) · [Meta Ads](Claude%20skills%20for%20Meta%20Ads/) · [Google Ads](Claude%20skills%20for%20Google%20Ads/) · [GA4](Claude%20skills%20for%20GA4/) · [Klaviyo](Claude%20skills%20for%20Klaviyo/) · [Agencies](Claude%20skills%20for%20agencies/)

---

## Skills

**Plan** is the Datadrew plan the skill needs. The connection itself is free on every plan; a few skills use Datadrew's computed analyses (cohorts, creative intelligence), which need a paid plan (AI Intelligence or above). **Without Datadrew** says whether the skill also works on pasted CSV exports.

| Skill | What it answers | Data | Plan | Without Datadrew |
|---|---|---|---|---|
| [out-of-stock-ad-spend](skills/out-of-stock-ad-spend/SKILL.md) | Which ads still point at products I can't ship? | Shopify inventory + Meta + Google | Free | Partly (4 exports, stale fast) |
| [profit-roas-by-product](skills/profit-roas-by-product/SKILL.md) | Which products make money after ad spend? | Shopify sales + unit cost + Meta + Google | Free | Yes |
| [hero-dormant-products](skills/hero-dormant-products/SKILL.md) | Which products are heroes, rising, fading, or selling with no ads? | Shopify + Meta + Google | Free | Yes |
| [new-vs-returning-by-month](skills/new-vs-returning-by-month/SKILL.md) | Is growth coming from new customers or the base? | Datadrew cohorts | **Paid** | Yes, with an orders export |
| [sale-post-mortem](skills/sale-post-mortem/SKILL.md) | Did BFCM (or any sale) actually pay? | Shopify + Meta + Google + Klaviyo | Free (richer on paid) | Yes |
| [discount-break-even](skills/discount-break-even/SKILL.md) | How much lift does a 20% discount need, and did past ones deliver it? | Margin + Shopify history | Free | Yes |
| [meta-what-changed](skills/meta-what-changed/SKILL.md) | Why did Meta performance move on that day: the store, tracking, a rule, or a person? | Shopify sales, sessions, stock + Meta history | Free | Partly |
| [meta-account-audit](skills/meta-account-audit/SKILL.md) | What's wrong with my Meta account, tracking first? | Meta + Shopify orders | Free | Partly |
| [meta-creative-fatigue](skills/meta-creative-fatigue/SKILL.md) | Which creatives to scale, iterate, kill, and what to brief next? | Datadrew creative intelligence | **Paid** | Partly (raw-metric fallback) |
| [google-search-term-waste](skills/google-search-term-waste/SKILL.md) | Which search terms waste money, and which negatives are safe? | Google Ads | Free | Yes |
| [pmax-product-leak](skills/pmax-product-leak/SKILL.md) | Where does Performance Max spend leak at product level? | Google Ads + Shopify stock and margin | Free | Yes |
| [agency-morning-check](skills/agency-morning-check/SKILL.md) | Which client stores had a spike, drop or tracking break yesterday? | Every client store in the workspace | Free | Not practically |
| [monday-client-report](skills/monday-client-report/SKILL.md) | The weekly client review, written | Shopify + Meta + Google + Klaviyo + GA4 | Free (richer on paid) | Yes |
| [klaviyo-flow-health](skills/klaviyo-flow-health/SKILL.md) | Which flows make money, which are missing or broken? | Klaviyo + Shopify | Free | Yes |
| [ga4-tracking-health](skills/ga4-tracking-health/SKILL.md) | Is GA4 tracking my Shopify sales well enough to trust its channel reports? | GA4 + Shopify (+ ads, optional) | Free | Yes |
| [ga4-landing-page-conversion](skills/ga4-landing-page-conversion/SKILL.md) | Which landing pages convert, and where should ads point? | GA4 + Shopify | Free | Yes |
| [cohort-ltv-by-first-product](skills/cohort-ltv-by-first-product/SKILL.md) | Which first products bring customers back? | Datadrew cohorts | **Paid** | Yes, with work |

Each `SKILL.md` has the same shape: Step 0 setup through the Datadrew MCP, when to use, data needed, a step-by-step method with numeric thresholds, the exact output format, guardrails, and the CSV fallback.

### What these skills will not claim

- **No LTV, CAC or ROAS per campaign, ad or creative.** There's no ad-to-order join. LTV is product-level and cohort-level only; CAC is blended.
- **No competitor spend, ROAS or sales.** Nobody outside the competitor has that data.
- **No real-time alerts.** Reads are live from the platform when you ask; scheduled checks are daily.
- **No changes to your store or ads.** Every recommendation is for a human to apply.
- **No memorised benchmarks.** "High CPM" means high against your own account's history, computed in the same answer.

---

## Shopify × Claude Benchmark

How well does an AI assistant answer the questions Shopify operators actually ask? The [`benchmark/`](benchmark/) folder is an open eval with **42 questions** adapted from real (anonymised) merchant questions, run under three conditions:

| Condition | Setup |
|---|---|
| **A** | Claude + CSV exports pasted into the chat |
| **B** | Claude + Shopify's own connector |
| **C** | Claude + Datadrew MCP |

Each answer is graded **correct / partially correct / wrong / refused / hallucinated number**, with tool calls and time recorded. Ground truth is computed from the raw platform data, independently of any assistant. It runs on a demo store only, never customer data, and every transcript gets published.

**Results: none yet.** See [`benchmark/results/`](benchmark/results/). We'll publish the first run with all transcripts, including the questions where Datadrew does worse.

- [questions.jsonl](benchmark/questions.jsonl) · [RUBRIC.md](benchmark/RUBRIC.md) · [METHOD.md](benchmark/METHOD.md)

---

## Works without Datadrew too

You don't need Datadrew to use most of these skills. Every skill includes a "Works without Datadrew" section that lists the exports to pull. The method and the guardrails are the valuable part, and they're MIT licensed.

What the connection adds: no weekly exports, the store and every ad platform in one chat, multi-store reach for agencies, and the same metric definitions as the Datadrew app every time.

---

## About Datadrew

[Datadrew](https://datadrew.io/?utm_source=github&utm_content=shopify-claude-skills) is an AI ads agent for Shopify brands and agencies, used by 1,000+ Shopify brands. The MCP gives your AI the data. **Drew**, Datadrew's AI ads agent, adds the judgment of an experienced media buyer and runs daily briefs. Datadrew is read-only: it recommends, and you make the changes. Start free at [app.datadrew.io](https://app.datadrew.io/?utm_source=github&utm_content=shopify-claude-skills). MCP hub: [datadrew.io/mcp](https://datadrew.io/mcp/?utm_source=github&utm_content=shopify-claude-skills).

## Common questions

**How do I install the skills in Claude Code?** `claude plugin marketplace add datadrew-analytics/shopify-claude-skills`, then `claude plugin install datadrew-shopify-skills@datadrew`. Or run `install.sh`, or copy the `skills/` folders into `~/.claude/skills/`.

**Do the skills need Datadrew?** No. Most run on pasted CSV exports; each skill lists the exports in "Works without Datadrew". With the free connector, Claude reads your live store and ad data itself, across every platform in one chat.

**Is the Datadrew MCP really free?** Yes. Connecting is free on every plan, including Free. Three skills use Datadrew's computed analyses (cohorts, creative intelligence), which need a paid plan; they're marked **Paid** in the table.

**Can it change my ads or my store?** No. The connection is read-only. Skills recommend; a person applies the change.

**Do they work in Cursor, ChatGPT or Claude Desktop?** Yes. The skills are plain Markdown and the connector URL is the same in every client. ChatGPT custom connectors need a Pro, Business or Enterprise plan.

**Does it work for agencies with many client stores?** Yes. One sign-in reaches every store in the workspace, and each store's data stays separate. Start with [agency-morning-check](skills/agency-morning-check/SKILL.md).

**Can I change a threshold?** Yes, edit the number in the `SKILL.md`. That's the point: the rule is in the file, versioned in git.

**Are they free?** Yes, all 17, MIT licensed, no signup to read or use them.

## Support

Questions or a skill you want added: [open an issue](../../issues/new/choose) or email **support@datadrew.io**.

## Contributing

New skills, fixes to thresholds, and benchmark questions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT. See [LICENSE](LICENSE). Privacy: [datadrew.io/privacy-policy](https://datadrew.io/privacy-policy).

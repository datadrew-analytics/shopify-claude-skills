# Shopify Claude Skills

**Free, open-source Claude skills for Shopify operators and agencies: the checks that need your store data and your ad data together.**

Most "Claude for ads" skills read one ad account. The questions Shopify teams actually ask (am I advertising products I can't ship, which products make money after ads, did the sale pay, which client is on fire this morning) need Shopify orders, inventory and products next to Meta, Google, GA4 and Klaviyo. These skills are written for that join.

Every skill is a plain `SKILL.md` you can read, fork and change. Every skill also says honestly whether it can run on CSV exports without any connector.

---

## Quickstart

### 1. Connect your data (free, read-only, about 2 minutes)

The skills are built to run on the **Datadrew MCP**: one connection to your Shopify store plus Meta Ads, Google Ads, GA4, Klaviyo and more. **60+ tools across 15 platforms. Free to connect on every plan, including Free. Read-only: nothing on the connection can change your store or ad accounts.**

You need a free Datadrew account at [app.datadrew.io](https://app.datadrew.io) with your Shopify store connected, plus whichever other platforms you want to ask about.

| Client | Setup |
|---|---|
| **Claude Code** | `claude mcp add --transport http datadrew https://mcp.datadrew.io` |
| **Claude (web or desktop)** | Settings → Connectors → Add custom connector → name it `Datadrew`, URL `https://mcp.datadrew.io` → Connect, sign in, pick a store |
| **ChatGPT** (Pro, Business and Enterprise plans) | Settings → Connectors → add a custom connector with the URL `https://mcp.datadrew.io` → sign in → turn it on in the chat's tool menu |
| **Cursor** (and Windsurf, VS Code, other MCP clients) | Add an MCP server with the URL `https://mcp.datadrew.io` over streamable HTTP. The client signs in through your browser |

To switch stores, ask the assistant to list your shops or switch to a named shop. Access can be revoked at any time from the Datadrew app. Details: [connection guide](https://help.datadrew.io/en/articles/14701074-connecting-datadrew-to-claude-chatgpt-and-other-ai-assistants) · [security and data access](https://help.datadrew.io/en/articles/14701083-about-the-datadrew-mcp-connection-security-data-access-and-revocation).

### 2. Add the skills

- **Claude Code:** copy any folder from `skills/` into `~/.claude/skills/` (all projects) or `.claude/skills/` (one project).
  ```bash
  git clone <this-repo-url> shopify-claude-skills
  cp -r shopify-claude-skills/skills/* ~/.claude/skills/
  ```
- **Claude (web or desktop):** zip a skill folder and upload it under Settings → Capabilities → Skills.
- **ChatGPT, Cursor and others:** skills are a Claude format, but each `SKILL.md` is plain Markdown. Paste it into a project's instructions, a custom GPT, or a Cursor rule.

### 3. Ask

Every skill starts with the same **Step 0**: the assistant calls `datadrew_setup_status`, checks the platforms that skill needs, and if one is missing gives you a one-time connect link (`datadrew_setup_link`) right in the chat. Then it loads Datadrew's own playbook for the analysis (`datadrew_load_skill`) before it queries anything. So a brand-new account can go from "run the out-of-stock check" to a connected store and an answer in one conversation.

> "Run the out-of-stock ad spend check for the last 7 days."
> "Across all my client stores, which ones had a spend spike or a revenue drop yesterday?"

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

[Datadrew](https://datadrew.io) is an AI ads agent for Shopify brands, used by 1,000+ Shopify brands. The MCP gives your AI the data. **Drew**, Datadrew's AI ads agent, adds the judgment of an experienced media buyer, runs daily briefs, and on the AI Ads CoPilot plan (early access) can execute approved Meta changes inside the Datadrew app. Start free at [app.datadrew.io](https://app.datadrew.io). MCP hub: [datadrew.io/mcp](https://datadrew.io/mcp/).

## Contributing

New skills, fixes to thresholds, and benchmark questions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT. See [LICENSE](LICENSE).

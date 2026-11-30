# Launch checklist

Internal checklist for publishing this repo. Nothing here has been done yet. **Remove this file (or move it to the private workspace) before the repo goes public**: it names internal people and files.

## Before going public

- [ ] Vikas confirms the tool names used in the skills match the live public MCP (they were read from the live connector on 30 Nov 2026).
- [ ] Vikas confirms which tools are paid-gated, and the plan name to show (the brief says AI Intelligence; the creative playbook says Creative Intelligence plan).
- [ ] Check the Claude and ChatGPT directory listings. **Do not say "in the Claude directory" or "in the ChatGPT app store"** until Vikas confirms they're live (both were in review at the 13 Nov brief).
- [ ] Run each skill once on the demo store in Claude Code and fix anything that errors. Record which ones were tested.
- [ ] Check the Claude.ai skill-upload path in the README (Settings → Capabilities → Skills) against the current UI.
- [ ] Re-read every file against the claim rules in `context/datadrew/MCP_Marketing_Brief_Nov13.md`.
- [ ] Decide the GitHub owner: the company org (e.g. `datadrew-analytics`) rather than a personal account, so it survives people changes.

## Repo name

Suggestions, best first:

1. `shopify-claude-skills` (matches the search "claude skills for shopify")
2. `shopify-ai-skills`
3. `shopify-mcp-skills`

Description (GitHub "About", ≤ 350 chars): *Free, open-source Claude skills for Shopify brands and agencies: out-of-stock ad spend, profit ROAS by product, BFCM post-mortem, Meta and Google audits, agency morning check. Runs on CSV exports or the free, read-only Datadrew MCP.* Homepage: `https://datadrew.io/mcp/`.

## Topics / tags

`claude` `claude-skills` `claude-code` `anthropic` `mcp` `model-context-protocol` `mcp-server` `shopify` `ecommerce` `shopify-analytics` `meta-ads` `facebook-ads` `google-ads` `performance-max` `ga4` `klaviyo` `marketing-analytics` `ai-agents` `llm-evaluation` `benchmark`

(GitHub allows 20 topics.)

## Where to submit

MCP directories (list the server, link the repo):

- [ ] Official MCP Registry (`registry.modelcontextprotocol.io`), published via the `mcp-publisher` CLI with a `server.json`. Ryze is listed there.
- [ ] Glama (glama.ai/mcp/servers)
- [ ] mcpservers.org
- [ ] PulseMCP
- [ ] Smithery (check it supports remote OAuth servers without self-hosting)
- [ ] Cursor's MCP directory / a Cursor plugin, if the effort is small
- [ ] PRs to awesome lists: `punkpeye/awesome-mcp-servers`, awesome-claude-skills style lists, awesome-shopify lists. One honest line each, no spam.

Skills distribution:

- [ ] Optional: add a `.claude-plugin/marketplace.json` so Claude Code users can install the skills as a plugin marketplace. Test before announcing.

Owned channels (after it's public):

- [ ] Link from `datadrew.io/mcp`, the help article, and the blog posts on out-of-stock ad spend, PMax and creative fatigue.
- [ ] One "one prompt, one answer" LinkedIn post per skill, using the README GIF style.
- [ ] Mention in the next merchant email and the agency sequence.

## README GIF to record

- **What:** the agency morning check across the 3 demo stores, then one click into the out-of-stock ad spend check for the flagged store. This shows the two things an ads-only connector can't do: multi-store, and inventory × spend.
- **Where:** Claude Code or Claude desktop, on the **demo workspace only**. No customer store names visible anywhere (sidebar, shop picker, tabs).
- **Length:** under 30 seconds, 1280 px wide, under 5 MB (GitHub renders large GIFs slowly). Speed up tool-call waits, and say so in the caption ("sped up 4x").
- **Caption:** the exact prompt typed.

## Measuring honestly

- **No star-buying, star-for-star swaps, or paid "GitHub growth" services.** No asking employees or friends to star in bulk. Stars bought now become a liability when someone audits the stargazers (we flagged exactly this in the Ryze teardown).
- **Stars and forks:** record weekly from the GitHub API (`gh api repos/<owner>/<repo> --jq '.stargazers_count,.forks_count,.subscribers_count'`). Track watchers-to-stars as a sanity ratio.
- **Traffic:** GitHub only keeps 14 days of views, clones and referrers. Snapshot weekly (`gh api repos/<owner>/<repo>/traffic/views`, `/traffic/clones`, `/traffic/popular/referrers`) into `work/shopify-claude-skills/metrics.csv` in the private repo.
- **Installs that matter:** new completed MCP sign-ins per week (Datadrew's own metric from the brief), and how many came after a repo visit. Ask Vikas whether the MCP sign-in can record a referrer or source (e.g. a `?ref=github` the OAuth flow keeps); if not, use a dedicated signup link in the README with UTM tags and count signups from it in PostHog.
- **Benchmark:** report clones of the benchmark folder and external result PRs, not star counts, as the proof the benchmark is used.
- **Report** all of the above in the weekly growth note, with the raw numbers, not a percentage of a tiny base.

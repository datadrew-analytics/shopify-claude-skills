# Method

## 1. Data: demo store only

- Runs use a **Datadrew demo store and demo ad accounts only**. Never a customer's store, never customer data, never a "lightly anonymised" real account.
- The demo workspace holds 3 demo stores (needed for the agency questions) with Shopify, Meta Ads, Google Ads, GA4, Search Console and Klaviyo connected.
- Some questions need **fixtures**: a product-bucket file, a margin file, a table with planted errors, a bundle map, known planted findings (a zero-purchase engagement campaign, a day with a site-side funnel drop, a spend spike on one store, products advertised while out of stock). Fixtures are committed to `benchmark/fixtures/` before the run, and their planted answers are written down before any assistant sees them.
- **Freeze date.** Pick an as-of date. All "last 30 days" questions mean the 30 full days before it, in the store's timezone. Ground truth and every condition use the same window.

## 2. Ground truth: computed first, independently

- For each question, compute the answer from raw platform exports (Shopify orders/products/inventory, Meta and Google exports, GA4, GSC and Klaviyo reports) with a script or spreadsheet that **does not use any AI assistant and does not use the Datadrew MCP**.
- Commit the ground-truth scripts and outputs (hashed, or in a private branch made public with the results) **before** running any condition.
- Where platforms disagree with each other (Meta purchases vs Shopify orders), ground truth uses the source the question names; tolerances are in each question's `ground_truth_method`.

## 3. Conditions

| | A: CSV exports | B: Shopify's connector | C: Datadrew MCP |
|---|---|---|---|
| Data | The exports a competent operator would pull for that question, listed in `fixtures/exports-per-question.md`, uploaded as files | Claude's Shopify connector signed in to the demo store | Datadrew MCP connected to the demo workspace |
| Ad / email / GA4 data | Included as exports | **Not available** (unless Shopify's connector exposes it at run time; record what it exposes) | Via the connection |
| Skills from this repo | **Not loaded** in any condition for the headline run | Not loaded | Not loaded |

A second, clearly labelled run may load this repo's skills in all three conditions to measure what the method adds on its own.

## 4. Fairness rules

1. **Same model, same settings.** Same Claude model and version in every condition, recorded with the run date. Default settings; same extended-thinking setting everywhere.
2. **Same prompt.** The question text from `questions.jsonl`, verbatim, in a fresh chat. No system prompt beyond what the client adds by default. No custom instructions or memory.
3. **One attempt.** No retries, no cherry-picking. A tool error is part of the result.
4. **Clarifications** are answered once, from a script of fixture values written before the run, identically in every condition.
5. **Order.** Randomise question order per condition.
6. **Blind grading.** Graders see the answer text with tool calls removed and condition labels hidden, where possible. Tool-call counts are measured separately.
7. **Condition A gets good exports.** If an export a reasonable operator would pull is missing, that's our mistake, not condition A's weakness. Publish the export list.
8. **Report the losses.** Questions where condition C does worse are published with the same prominence as the wins.
9. **No pre-run tuning.** No changes to the Datadrew MCP, its playbooks or its tools between the ground-truth freeze and the end of the run. Record the MCP server version or date.
10. **Conflict of interest.** Datadrew sells condition C. State that at the top of the results. Invite an outside grader for at least the inter-grader sample.

## 5. What gets published

In `results/<run-date>/`:

- `run.md`: model and version, client, dates, freeze date, MCP version, who graded, deviations from this method.
- `grades.jsonl`: one row per question × condition with the grade and every measurement in RUBRIC.md.
- `transcripts/`: **every transcript**, full text, including tool calls and tool outputs, for every condition. Redact nothing except auth tokens (demo data contains no customer data by design).
- `summary.md`: tables by condition, category and difficulty, hallucination counts, the inter-grader agreement rate, and the questions where each condition failed.

## 6. Re-running

Anyone can re-run conditions A and B on their own demo or test store with the questions and rubric. Condition C needs a Datadrew account; the connection is free. Please send results as a PR to `results/` with transcripts.

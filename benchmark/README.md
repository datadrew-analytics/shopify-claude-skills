# Shopify × Claude Benchmark

An open eval of how well an AI assistant answers real Shopify-operator questions, under three data conditions:

| Condition | What the assistant has |
|---|---|
| **A** | Claude + CSV exports pasted or uploaded into the chat |
| **B** | Claude + Shopify's own connector |
| **C** | Claude + the Datadrew MCP (`https://mcp.datadrew.io`) |

- [`questions.jsonl`](questions.jsonl): 42 questions, each with category, difficulty, data sources, expected behaviour and how ground truth is computed.
- [`RUBRIC.md`](RUBRIC.md): how each answer is graded.
- [`METHOD.md`](METHOD.md): how a run is done, and the fairness rules.
- [`results/`](results/): **no results yet.**

The questions are adapted from real questions Shopify brands asked an AI analyst in 2026, paraphrased and anonymised (no brand, category, country, revenue band or product names), plus the demo prompts Datadrew uses publicly. Four are trap questions where the right answer is to decline or caveat.

Datadrew wrote this benchmark and sells condition C. Read METHOD.md for how we try to keep that from biasing the result, and check the transcripts yourself.

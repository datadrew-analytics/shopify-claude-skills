# Contributing

Thanks for helping. Skills, threshold fixes, CSV fallbacks and benchmark questions are all welcome.

## Adding or changing a skill

1. One folder per skill under `skills/`, named in lowercase-with-hyphens. The folder holds a `SKILL.md`.
2. `SKILL.md` starts with YAML frontmatter:
   ```yaml
   ---
   name: same-as-folder-name
   description: What it does and when to use it, including the phrases a user would say. One paragraph.
   ---
   ```
3. Then, in this order:
   - **Install the data connection** block (copy from an existing skill; keep the plan line accurate: Free or Paid).
   - **When to use**
   - **Data needed**: a table of data, source, and the tool that reads it.
   - **Method**: numbered steps with numeric thresholds. Write the threshold, not "if it's high".
   - **Output format**: the exact table or block the answer should produce.
   - **Guardrails**: what the skill must not claim, and the caveats the answer must carry.
   - **Works without Datadrew**: which exports make it work on CSVs, or say plainly that it doesn't.

## House rules for every skill

- **Every number comes from data.** Never ask the model to fill a gap with a typical value.
- **No memorised benchmarks.** Compare an account with its own history.
- **Sufficiency floors.** Don't rank ads, products or terms on thin data. State the floor.
- **No per-ad LTV or CAC.** No ad-to-order join exists here. Product-level and cohort-level only; CAC is blended.
- **No competitor spend, ROAS or sales.**
- **Read-only voice.** "Recommend pausing X", never "I'll pause X".
- **Don't say "real-time".** Reads are live from the platform when asked; scheduled checks are daily.
- **Only reference tools that exist.** If you're unsure a tool name is current, describe the data instead and let the assistant discover the tool.
- **No real store data** in examples, issues or PRs. Use made-up numbers clearly marked as illustrative, or the demo store.

## Benchmark questions

Add a line to `benchmark/questions.jsonl` with every field filled (`id`, `question`, `category`, `difficulty`, `data_sources`, `ground_truth_method`, `expected_behavior`, `related_skill`, `datadrew_plan_needed`, `origin`). The `ground_truth_method` must be computable from raw exports without an AI assistant, and must state a tolerance. Questions must be anonymised: no brand, product, category or country that could identify a real store.

## Benchmark results

Results PRs go in `benchmark/results/<run-date>/` and must include every transcript. Partial runs are fine if labelled partial. See `benchmark/METHOD.md`.

## Process

Open an issue first for a new skill so we can check it isn't a duplicate. Small fixes can go straight to a PR. By contributing you agree your contribution is licensed under the MIT license in this repo.

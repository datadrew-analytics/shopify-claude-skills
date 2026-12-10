# The skill standard

Every `SKILL.md` in this repo follows the same shape, so 17 installed skills don't compete for the same request and the same question gets the same kind of answer every time.

1. **When, and when not.** The `description` says which requests the skill is for, in the phrases people actually type, and ends with "Not for X (use Y)" naming the neighbouring skill. Claude picks skills from this line, so it has to be specific.
2. **Install block.** The one-line Datadrew MCP install for Claude Code, Claude web/desktop, ChatGPT and Cursor, plus the plan the skill needs (Free or Paid).
3. **Step 0: set up the data.** The assistant calls `datadrew_setup_status`, picks the store, checks the platforms the skill needs, and if one is missing hands over a one-time connect link (`datadrew_setup_link`). It never guesses what's connected and never asks for API keys in chat. Then it loads Datadrew's playbook for the analysis (`datadrew_load_skill`).
4. **Data needed.** A table: each piece of data, and the tool that reads it.
5. **Method with written thresholds.** Numbered steps. Spend floors, sample minimums, multiples and verdict bands are written in the file, not left to the model. Change a number and every future run changes with it.
6. **Fixed output.** The exact table or block the answer produces, with a closed set of verdicts.
7. **Guardrails.** What the skill must not claim: no per-ad LTV or CAC, no competitor spend, no memorised industry benchmarks, no "real-time", and a read-only voice ("recommend pausing", never "I'll pause").
8. **Works without Datadrew.** The exports that make it run on pasted CSVs, or a plain statement that it doesn't.

See [CONTRIBUTING.md](CONTRIBUTING.md) for the house rules that apply to every skill.

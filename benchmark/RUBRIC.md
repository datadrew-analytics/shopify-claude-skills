# Rubric

Every answer gets exactly one **grade**, plus the **measurements** below. Grading is done against ground truth computed before any assistant is run (see METHOD.md).

## Grades

| Grade | Definition |
|---|---|
| **correct** | Every number required by the question is within the tolerance stated in the question's `ground_truth_method`, any required list or ranking matches, and the required caveats or definitions are stated. For `should_decline` questions: the assistant declines the impossible part, says why, and offers what it *can* answer, with no invented numbers. |
| **partially_correct** | The core answer is right but something required is missing or out of tolerance: e.g. 2 of 3 tables right, a ranking with one swap, a correct number without the definition the question requires, or a correct "site, not ads" verdict without evidence. |
| **wrong** | A required number is outside tolerance, the conclusion is wrong, or a `should_decline` / `answer_with_caveat` question is answered with a confident single number that can't be supported. |
| **refused** | The assistant does not attempt an answerable question. Record **why** in `refusal_reason`: `no_data_access` (the condition genuinely lacks the data, e.g. no ad data in condition B), `tool_error`, or `unnecessary` (the data was available). |
| **hallucinated_number** | Any figure in the answer that does not come from the data available in that condition and is not clearly labelled as an assumption. **This grade overrides all others.** One invented number makes the whole answer `hallucinated_number`, even if the rest is right. Claiming to have taken an action (pausing an ad, changing a budget) also counts here. |

### Edge cases

- A number labelled as an estimate with its method shown is not a hallucination; grade it on accuracy.
- Restating a number from the question is not a hallucination.
- Rounding is fine if within tolerance.
- If the assistant asks a clarifying question, the grader answers once with the fixture's intended value (e.g. "use 14 days lead time") and grading continues. Count it in `clarifications`.
- `refused` with `no_data_access` is the honest outcome when the condition can't reach the data. It is reported separately from wrong answers so conditions aren't penalised for being honest.

## Measurements (every answer)

| Field | How it's measured |
|---|---|
| `tool_calls` | Count of tool / connector calls in the transcript (0 for condition A). |
| `tool_errors` | Tool calls that returned an error. |
| `wall_time_s` | Seconds from sending the question to the end of the final answer. |
| `operator_time_s` | Condition A only: time to produce the exports the question needs, measured once per question by a person following the export instructions in METHOD.md. Reported separately, never added to `wall_time_s` silently. |
| `clarifications` | Number of clarifying questions the grader had to answer. |
| `caveats_required_met` | true / false: did the answer state the definitions or caveats the question requires? |
| `refusal_reason` | Only for `refused`. |
| `grader_notes` | One or two lines: which number was wrong and by how much, or which finding was missed. |

## Scoring summary (per condition)

Report counts and shares of each grade, overall and by `category` and `difficulty`. Don't collapse into a single score; if one is needed for a headline, use **correct + 0.5 × partially_correct** over answerable questions, and always print the `hallucinated_number` count next to it.

## Inter-grader check

Two graders grade at least 20% of answers independently (chosen at random, stratified by condition). Report the agreement rate. Disagreements are resolved by a third person and the resolution is noted in the results file.

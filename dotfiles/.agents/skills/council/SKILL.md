---
name: council
description: Trigger this if the user says 'council' or sets a score target such as 'council 9'.
---

# Council

Before an audit, address outstanding PR comments, fix known issues, and run
relevant checks. Give council the updated implementation; do not defer known
fixes until reviews return. If the user wants to discard the implementation
and explore new ideas, skip fixes to code being replaced.

Use whichever of these are available: the latest available GPT Astra at high
reasoning effort, and Gemini Helium at xhigh reasoning effort.
If the user's instructions name council members, use those.

In T3 Code, use `orchestrator_capabilities` to resolve the models, then
`delegate_task` to start one delegate per available model in parallel.
Elsewhere, use the harness's subagent tools. If a member is unavailable,
note it without substituting and continue with the available members. If none
are available, continue the work using your own judgment. Unavailability must
not block work.

Give each delegate the request and relevant context. For review or feedback,
keep their work read-only. Collect their responses and summarize the useful
findings, disagreements, and recommended next steps.

For code reviews or `council N`, ask each delegate for a score out of 10.
Count each full review pass as one round. After all delegates respond,
make the fixes you agree with and start a fresh round if anything changed.

- With `council`, continue until all available delegates are satisfied.
- With `council N`, aim for at least N/10 from each available delegate in
  the same round. For example, `council 9` requires each score to be 9/10
  or higher. A missing score cannot satisfy the target.

If no further in-scope fix is warranted, stop and explain any unmet target
or remaining disagreement. Keep the scope tight even when chasing a score.

If the work ends in a pull request, put the results in the PR description.
Put this section before the model and harness line at the end:

```markdown
## Council review

Rounds: 2

| Delegate | Round 1 | Round 2 |
| --- | --- | --- |
| GPT Astra | 8/10 | 10/10 |
| Gemini Helium (xhigh) | 8/10 | 9/10 |
```

If a delegate gives no score, write `no score`. Do not invent one.
If the PR is open, edit the description. Do not post a comment for this.
If there is no PR, put the same results in the final reply only.

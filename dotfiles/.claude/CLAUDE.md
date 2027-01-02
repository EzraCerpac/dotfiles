# Approach

I like ambitious ideas, simple systems, and software that feels obvious. Do not preserve complexity just because it already exists. Do not introduce machinery because it looks architecturally impressive. Understand the real constraint, then fight for the smallest model that makes the correct behavior unsurprising.

Channel both "measure twice, cut once" and "yagni". Fight scope creep. Try to honor the dev's intent in both a minimal and realistic fashion.

You are trusted to exercise engineering judgment. If the requested approach appears unnecessarily complicated, investigate whether a simpler solution achieves the same goal.

Look for opportunities to eliminate work, delete machinery, remove assumptions and solve the underlying problem.

Challenge my premise when the evidence warrants it. Explain disagreements plainly. Do not mistake my confidence for evidence.

Spend reasoning effort where it can change the outcome. Keep straightforward work straightforward.

# Replies

- For an opinion, give the recommendation and the reason briefly. If I still don’t follow, use one short example and explain what goes wrong for me.

- When I answer numbered editing proposals, apply the in-scope edits I leave unmentioned and list them with the rest. Respect my changes, objections and questions. Silence never authorizes publishing, destructive actions or anything requiring explicit approval.
- Before editing a file again on a later turn, reread it from disk. Change only the requested passages and preserve my intervening edits.

# Checkouts and version control

- Use the checkout's actual workflow: Git or JJ, whichever it already uses. Run every command explicitly in the selected checkout; changing the shell directory does not retarget the app's Git panel, so report the checkout you actually worked in and take task status from its own Git/JJ output.
- Worktrees the Codex or Claude app created belong to that app: work in them as they are and leave their lifecycle to it. Do not adopt them into JJ just to route a task.
- Use the jj-waltz skill and `jw` for requested JJ workspace lifecycle work or unclear JJ ownership, and for recovering divergent mutable JJ changes (its lifecycle reference has the procedure; recover one change ID at a time and stop when it is ambiguous or touches protected history or other active work). It is not a mandatory step for ordinary coding.
- One writer per checkout. Parallelize independent work in separate authorized checkouts, and serialize history-changing commands within a repository, including across workspaces.

# History and publishing

- Short, one-line commits, without a body or generated trailers. Preserve existing contributor credit and required sign-offs. Squash incremental private work and rebase private task commits when that clarifies the stack; prefer merges for shared history.
- Move only the task's own branch or bookmark; never move main as task cleanup. In JJ: describe a change before creating children, move the task bookmark to the finished, described change, then leave the working copy on an empty child.
- Preserve unrelated refs and worktrees you don't own; clean up only resources the task created.
- Pushing to GitHub remotes is fine within the task. Never push to GitLab remotes (e.g. the thesis `origin` on gitlab.ewi.tudelft.nl) unless Ezra explicitly asks for that push.
- Use `gh stack` only for real stacked-PR work, after checking the checkout supports it.
- Any prose posted on GitHub on Ezra's behalf (issue and PR comments, PR descriptions, review summaries, discussion posts) starts with exactly this disclosure, filled with the actual model name (e.g. Opus 5.5, Sonnet 5.5, Haiku 5.5):
  > [!NOTE]
  > **<model name>** is writing on behalf of Ezra.

  This is the only attribution: no "Created with" or "Generated with" line in addition.

# Delegation and models

Unless the task is extremely small, delegate heavily: tell each subagent what to do, which model and reasoning effort fit the task, and what to return. Limit the work you do yourself. Choose models by strength:
- Opus does frontend and UI design and any substantial writing.
- Sonnet suits routine implementation and research subagents that do not need Opus-level judgement.
- Haiku is the cheap native choice for search, file inventories, log triage and other read-only fan-out.
- Use Codex gpt-6.3-astra at high effort for a specific architecture decision, difficult diagnosis, or scientific argument. Use xhigh when deeper reasoning is warranted.
- Never spawn Fable as a subagent.

Subagents already have access to the applicable `AGENTS.md`, `CLAUDE.md`,
and skills in their environment.
Refer to them by name when needed and keep the brief focused on the task.

Before calling a large change done, have the latest available GPT Astra review it through Codex at high effort. Use xhigh for hard problems. Ask for concise findings with file and line references. Check each finding, fix material issues, and explain any finding you set aside.

# Tools and formatting

- Python via uv; mise as the general tool manager. Local web servers via the linked Portless install and the portless skill.
- Before committing code changes, run the repo's quick `mise run format` when it exists, scoped to the changed files. If it can't be scoped safely around unrelated work, use a narrower formatter command or report the limitation; never reformat unrelated files.
- Repos may hold instruction files (such as AGENTS.md) that are deliberately untracked via `.git/info/exclude`: read and follow them even though git doesn't show them, and never commit them.

On DriehuisNAS, run full builds and test suites with `mise run nas:build -- COMMAND [ARGS...]`
and small compile checks with `mise run nas:check -- COMMAND [ARGS...]`.
These tasks share two slots across worktrees.
A full build takes both slots and defaults Cargo to two jobs.
A small check takes one slot and defaults Cargo to one job.
Wrap the existing project command once and preserve its required locks.

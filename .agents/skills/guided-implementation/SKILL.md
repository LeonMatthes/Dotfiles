---
name: guided-implementation
description: Plan a larger change with Leon, guide a Sol implementer, review each commit with Claude, then use SCR for Leon’s final review.
---

# Guided Implementation

The main agent guides the work and keeps it within the agreed scope.
The Sol subagent writes the code, including review fixes.

## Plan first

Discuss the design with Leon. Agree on what to change, what to leave
alone, and how to split the work into commits. Include the main API
changes and tests for each commit.

Wait for Leon to approve implementation.

## Implement and review

For each planned commit:
1. Give a Sol subagent the plan, scope limits, and required tests.
   Require it to read and follow [code-style](../code-style/SKILL.md)
   before writing or changing code, including review fixes.
2. Check that its changes follow the plan.
3. Use [claude-review](../claude-review/SKILL.md), giving Claude the
   agreed scope and accepted limitations.
4. Have the implementer fix confirmed issues within scope.

When all commits are ready, use [scr-review](../scr-review/SKILL.md)
for Leon’s commit-by-commit review, unless he has asked to defer it.

## Keep the scope under control

Do not expand the work just because an implementer or reviewer suggests
a fix—even if it calls the issue a blocker.

If a fix may go beyond the agreed plan, investigate the cause before
asking Leon to approve changes. Pausing implementation does not mean
pausing diagnosis. Explain what you found, what remains uncertain, and
the smallest proposed fix. Respect an explicit request to stop all work.

Ordinary choices and fixes within the agreed plan do not need another
approval. If unsure where the boundary is, ask.

Carry Leon’s scope decisions into later implementation and review
prompts. Leave accepted limitations alone unless new evidence changes
their consequences.

---
description: Plan phase. Turn story + research into a step-by-step plan for human approval. No code changes.
argument-hint: "<story folder>"
disable-model-invocation: true
---
Read `docs/stories/$0/story.md` and `docs/stories/$0/research.md`. Write `docs/stories/$0/plan.md` with:
1. Steps in order, each small enough to review, with the files it touches.
2. Tests to write FIRST, mapped to each acceptance criterion. Each test must fail for the right reason before the code exists.
3. Migrations, if any, and why they are safe (locks, reversibility).
4. What will be verified automatically, and what needs a human check.
5. Anything out of scope you noticed.

Do not write code. Stop and ask: "Approve this plan, or what should change?"

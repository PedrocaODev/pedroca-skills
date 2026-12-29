---
name: to-questionnaire
description: Draft a Markdown questionnaire for one recipient whose input can change a decision.
disable-model-invocation: true
---

Draft a document the user can share with one person or use in a meeting. Leave delivery to the user.

## Identify what the recipient can resolve

1. Recover the decision, recipient and known constraints from the request, earlier answers and relevant records. A role can identify the recipient. If these are clear, draft directly.
2. Check available evidence. Separate facts you can establish, choices the user owns and input only the recipient can provide.
3. If different readings of the audience or purpose change the questions, use `/align-intent` for that choice alone. Put questions only the recipient can answer in the draft.
4. For each proposed question, identify what a different answer would change. Keep questions that affect the decision or satisfy an explicit request. Remove duplicates and facts already established unless the user needs independent confirmation.

If no questions remain, report what resolves the decision and cite the evidence. Skip an empty questionnaire.

## Draft for the recipient

Lead with the decision and how the answers will affect it. Include only context the recipient needs and the user can share. Include names, deadlines and effort estimates only when supplied.

Put the most consequential question first. Give each question one subject and a blank answer line directly below it. Use neutral wording. Offer choices only when the evidence supports a specific set of alternatives. Allow partial answers and uncertainty. Mark follow-ups that depend on an earlier answer.

One question can be enough. Group longer lists by theme. Explain why a question matters only when the connection is unclear.

Example for a payment provider that already documents how to retrieve payment status

```markdown
# Recovering an interrupted payment

We need to decide how long the app can recover a payment after a restart.

## How long after submission can we retrieve a payment by its original reference?

>
```

## Deliver the draft

Check that each requested topic has a question or an answer backed by evidence. Flag any remaining decision outside the recipient's authority to the user. Write `to-questionnaire-<slug>.md` in the current directory unless the user specified another destination. Report the path and the decision the answers will inform.

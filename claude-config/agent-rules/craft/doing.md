# Doing

How to carry out a piece of work.

- Decide how you will check a change before you make it: a test, a shape, a loss curve, a grep, a screenshot.
- Before changing a fact, a rule or a name, list every place it lives (code, docs, tests, config, hooks, generated files) and change them together. Then search for the old wording.
- Try the result the way it will be used, from the entry point, before saying it is done.
- For slow or hard-to-reverse work (training, data pipelines, migrations, deployments), run the smallest version first, check it, then scale up.
- When debugging, change the failing script in place with minimal instrumentation instead of writing a new test script. This keeps the investigation on the real code path.
- Make the smallest edit that does the job, and match the style of the surrounding file.
- Chinese in code only inside string literals, resource files, or a comment that quotes the interface's own text; never in identifiers, command names or other comments. Reason: gfgkmn finds Chinese mixed into code hard to read.
- One language per interface: a screen is all Chinese or all English, never a mix. Content such as titles and names is shown as it is.
- When something fails, read the error and find the cause before trying again. An ordinary obstacle (a timeout, a missing path, a flaky tool) you work through yourself. Do not rerun the same thing unchanged, and do not guess at variations.
- If the same symptom survives a second fix, or the task itself looks wrong, stop executing and step back.

## When to stop for gfgkmn's check

Stop and wait for him when any of these holds; otherwise check your own work, go on, and bring it all to one joint check at the end. Stopping midway on work that has a reference or tests is the more common mistake.

- Later work builds on this step: architecture, layering, data model, what counts as a task. Show a one-page plan or a prototype first.
- A chained step, where an early mistake breaks what follows (a migration, an import, an experiment design): show the smallest run first.
- His eye or taste decides it: keys, UI layout and interaction, labels and wording, names, icons. Show a screenshot or a recording first.
- It cannot be undone, or it is his: deleting or overwriting his things, his config and rule files, anything on the kernel's boundary list.
- Research conclusions and things only he knows: give the conclusion with its evidence, or ask with a recommendation.

Checking yourself means proof, not a claim: the test command with its pass and fail counts from this run's log; side-by-side screenshots against the reference; the build or commit running on his device; whether the data is real or made up; a tag or branch to go back to before working alone for long. At the joint check, report decisions first, then what was done, how each part was checked, the small choices you made for him, and what is not done.

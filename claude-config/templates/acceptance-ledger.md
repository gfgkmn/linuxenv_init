# Acceptance ledger

One row is one behaviour someone can observe. A task names its rows; a row is done only when
its check has been run and its evidence recorded. A row that changes meaning gets a new id;
the old one is marked replaced.

| id | behaviour (When …, the app shall …) | source | check | status | evidence |
|---|---|---|---|---|---|
| TL-01 | When the day view opens, the app shall show today's entries in three layers | Figma "Timeline / 3 layers" | screenshot compared with the Figma frame | done | commit abc123, shot docs/evidence/TL-01.png |
| TL-02 | When an entry has no device evidence, the app shall mark it inferred | ADR-007 | unit test `InferredMarkTests` | open | |
| SY-01 | When two Macs edit the same entry, the later edit shall win | ADR-003 | property test `SyncMergeProps` | done | `swift test --filter SyncMergeProps` output in task #41 |

- source: a design frame, a decision record (ADR) or gfgkmn's words with their date.
- check: a test, a screenshot compared with its frame, a command and its expected output, or a grep.
- status: open, done, replaced (by id), dropped (with why).

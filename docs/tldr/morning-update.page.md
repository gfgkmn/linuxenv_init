# morning-update

> Routine updates (macOS list, mas, brew, Doom, repos) on both Macs at once.
> More information: <~/Applications/linuxenv_init/docs/man/morning-update.1.md>.

- Show what would run, without running it:

`morning-update {{[-n|--dry-run]}}`

- Run system and Doom updates on both Macs:

`morning-update`

- Also sync the repositories:

`morning-update {{[-a|--all]}}`

- Run on this Mac only:

`morning-update {{[-l|--local]}}`

- Run only one step:

`morning-update --only {{system|doom|repos}}`

- Run without questions, using the defaults:

`morning-update {{[-y|--yes]}}`

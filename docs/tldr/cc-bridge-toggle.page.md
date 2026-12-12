# cc-bridge-toggle

> Turn the Emacs cc-bridge hooks off or on for one Claude Code session.
> More information: <~/Applications/linuxenv_init/docs/man/cc-bridge-toggle.1.md>.

- Toggle the current session (from inside Claude Code):

`!cc-bridge-toggle`

- Toggle a specific session by UUID:

`cc-bridge-toggle {{session_uuid}}`

- See which sessions are currently excluded:

`cat ~/.claude/cc-bridge-disabled-uuids`

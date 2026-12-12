# session.py

> Manage Claude Code sessions: browse, search, rename, migrate, export.
> More information: <~/Applications/linuxenv_init/docs/man/session.py.1.md>.

- Browse sessions with fzf:

`session.py`

- Search all fields of all sessions:

`session.py search {{text}}`

- Show session statistics:

`session.py stats`

- Move sessions after a project folder moved:

`session.py migrate {{path/to/old}} {{path/to/new}}`

- Render a session as HTML in Chrome:

`session.py view {{session_id}}`

- Show the options of a subcommand:

`session.py {{subcommand}} --help`

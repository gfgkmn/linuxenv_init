# chrono

> Machine-readable access to Chronovigil time tracking (JSON when piped).
> More information: <~/Applications/linuxenv_init/docs/man/chrono.1.md>.

- Show what is being tracked now:

`chrono`

- Show today's timeline:

`chrono day`

- List time entries as JSON:

`chrono entries | jq .`

- Start, stop or switch the timer:

`chrono {{start|stop|switch}}`

- Show the stable data schema:

`chrono schema`

- Show the options of a subcommand:

`chrono {{subcommand}} --help`

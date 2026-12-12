# cc-bridge-worker

> Start, steer, read and stop worker agent sessions through claude-code-bridge.
> More information: <~/Applications/linuxenv_init/docs/man/cc-bridge-worker.1.md>.

- Start a worker from a brief file in its own git worktree:

`cc-bridge-worker start --task-file {{brief.md}} --worktree --level low`

- Start a read-only thinker with a short task:

`cc-bridge-worker start --task {{"review the parser"}} --role thinker`

- Send the next prompt to a worker:

`cc-bridge-worker send {{w3}} --text {{"also add tests"}}`

- Read a worker's transcript and latest report:

`cc-bridge-worker read {{w3}}`

- See a worker's terminal right now:

`cc-bridge-worker read {{w3}} --screen`

- List workers (all of them with --all):

`cc-bridge-worker list {{--all}}`

- Show a worker's worktree diff:

`cc-bridge-worker diff {{w3}}`

- Commit listed files on the worker's branch:

`cc-bridge-worker commit {{w3}} --message {{"msg"}} --file {{path/to/file}}`

# aichat

> All-in-one LLM command-line tool: chat, roles, sessions, RAG and shell commands.
> More information: <https://github.com/sigoden/aichat>.

- Start an interactive chat:

`aichat`

- Ask a one-off question:

`aichat {{question}}`

- Ask with a specific model:

`aichat {{[-m|--model]}} {{provider:model}} {{question}}`

- Include files, directories or URLs as context:

`aichat {{[-f|--file]}} {{path/to/file}} {{question}}`

- Turn a natural-language request into a shell command and run it:

`aichat {{[-e|--execute]}} {{find large files in this folder}}`

- Output code only:

`aichat {{[-c|--code]}} {{a python function that parses ISO dates}}`

- Start or join a named session:

`aichat {{[-s|--session]}} {{name}}`

- List the available models:

`aichat --list-models`

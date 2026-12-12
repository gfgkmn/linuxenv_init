# json_probe

> Show the structure of a JSON or JSONL file: keys, types and sampled array items.
> More information: <~/Applications/linuxenv_init/docs/man/json_probe.1.md>.

- Show the structure of a file:

`json_probe {{path/to/data.jsonl}}`

- Limit the depth:

`json_probe {{[-d|--max-depth]}} {{5}} {{path/to/data.json}}`

- Sample more array items, compact output:

`json_probe {{[-s|--sample-size]}} {{20}} {{[-c|--compact]}} {{path/to/data.jsonl}}`

- Read from stdin:

`cat {{path/to/data.json}} | json_probe`

# ithoughts-tool

> Read and edit iThoughtsX mind maps (.itmz) as JSON trees.
> More information: <~/Applications/linuxenv_init/docs/man/ithoughts-tool.1.md>.

- Print the tree of the map open in iThoughtsX:

`ithoughts-tool read`

- Print the tree of a specific map file:

`ithoughts-tool --file {{path/to/map.itmz}} read`

- Find nodes by text:

`ithoughts-tool find {{pattern}}`

- Add child nodes under a node:

`ithoughts-tool add {{parent_uuid}} '[{"text":"{{new node}}"}]'`

- Change one field of a node:

`ithoughts-tool set {{uuid}} {{text}} {{"new text"}}`

- Create a new map:

`ithoughts-tool create {{path/to/map.itmz}} {{"Root topic"}}`

- Render $$...$$ formulas as images (start the server first):

`ithoughts-tool latex-server & ithoughts-tool latex`

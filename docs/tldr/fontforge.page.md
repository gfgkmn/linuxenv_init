# fontforge

> Font editor; also runs scripts to convert and process fonts.
> More information: <https://fontforge.org/docs/scripting/scripting.html>.

- Open the editor:

`fontforge`

- Open a font file in the editor:

`fontforge {{path/to/font.ttf}}`

- Convert a font to another format:

`fontforge -lang=ff -c 'Open($1); Generate($2)' {{path/to/input.otf}} {{path/to/output.ttf}}`

- Run a Python script on a font:

`fontforge -lang=py -script {{path/to/script.py}} {{path/to/font.ttf}}`

- Print the version:

`fontforge -version`

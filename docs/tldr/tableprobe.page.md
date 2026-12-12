# tableprobe

> Quick look at a table file (csv, tsv, parquet, xlsx, json, ...) with pandas.
> More information: <~/Applications/linuxenv_init/docs/man/tableprobe.1.md>.

- Show rows and columns:

`tableprobe --method shape {{path/to/data.parquet}}`

- List the column names:

`tableprobe --method columns {{path/to/data.csv}}`

- Print the data:

`tableprobe --method demodata {{path/to/data.xlsx}}`

- Show summary statistics:

`tableprobe --method describ {{path/to/data.csv}}`

- Convert to CSV in the current directory:

`tableprobe --method to_csv --encoding {{gbk}} {{path/to/sheet.xlsx}}`

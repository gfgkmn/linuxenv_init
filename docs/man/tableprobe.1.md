# tableprobe(1)

## 名称

tableprobe

## 用法

```
tableprobe --method {columns,to_csv,shape,demodata,describ} [--encoding ENC] TABLE_FILE
```

## 说明

用 pandas 快速查看表格文件。支持 csv、tsv、parquet、xlsx、xls、json、jsonl、feather、pickle、pkl、h5、hdf5、orc、sas7bdat、dta、spss。

## 选项

`--method columns`：列名；`shape`：行数和列数；`demodata`：打印数据；`describ`：统计描述；`to_csv`：在当前目录写一个同名 `.csv`。
`--encoding ENC`：`to_csv` 写文件用的编码，默认 utf-8。

## 例子

```
tableprobe --method shape data.parquet
tableprobe --method to_csv --encoding gbk sheet.xlsx
```

## 相关文件

`to_csv` 会在当前目录写文件（同名会被覆盖）。

## 注意与待确认

- `--method` 是必填的；不给时 argparse 打印用法并退出（2026-12-11 修好了以前的 KeyError）。
- 需要 pandas；读 Excel 还需要 openpyxl 或 xlrd。

## 来源

`~/Applications/linuxenv_init/bin/tableprobe`（与副本相同）

---
草稿，General Maintainer 2026-12-07，根据源码和 `--help` 编写。源文件：linuxenv_init/docs/man，用 docs/build.sh 生成。

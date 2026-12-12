# json_probe(1)

## 名称

json_probe

## 用法

```
json_probe [options] FILE
cat FILE | json_probe [options]
```

## 说明

分析 JSON 或 JSONL 的结构：列出各层的键和类型，数组抽样若干项。对 JSONL 只分析第一行。

## 选项

`-d`, `--max-depth N`：最大分析深度，默认 10。
`-s`, `--sample-size N`：数组抽样项数，默认 10。
`-c`, `--compact`：紧凑输出。
`-h`, `--help`：帮助。

## 例子

```
json_probe data.jsonl
json_probe -d 5 data.json
json_probe -s 20 --compact data.jsonl
```

## 相关文件

依赖 `jq`。

## 来源

`~/Applications/linuxenv_init/bin/json_probe`（与副本相同）

---
草稿，General Maintainer 2026-12-07，根据源码和 `--help` 编写。源文件：linuxenv_init/docs/man，用 docs/build.sh 生成。

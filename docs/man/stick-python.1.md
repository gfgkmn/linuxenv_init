# stick-python(1)

## 名称

stick-python

## 用法

```
stick-python VERSION
```

## 说明

把 Homebrew 的默认 python 固定为某个版本：在 `/opt/homebrew/bin` 里，把 shebang 指向该版本的脚本移进 `pythonXY/` 子目录并建立链接；然后把 `python`、`python3`、`pip`、`pip3`、`2to3`、`idle3`、`pydoc3`、`python-config`、`python3-config`、`wheel`、`wheel3` 重新链接到该版本。

## 选项

`VERSION`：如 `3.14`，只取主版本号和次版本号。

## 例子

```
stick-python 3.14   # Mac mini
stick-python 3.10   # MacBook Pro
```

## 相关文件

`/opt/homebrew/bin/`（会移动文件、删除并重建链接）

## 注意与待确认

- 它会改动 `/opt/homebrew/bin`，不能用 `--dry-run` 预览。
- 第一行注释里的 `StartCMD` 路径（`/Users/gfgkmn/Configs/stick-python.sh`）已经过时。
- 待确认：`wheel${版本}` 不存在时会留下失效的链接。

## 来源

只在 `~/Applications/bin/stick-python`，没有找到 git 仓库副本（据 morning-update 的注释，此目录在两台 Mac 之间同步，但不在版本管理中）。（kernel 规则要求 brew 升级后运行它）

---
草稿，General Maintainer 2026-12-07，根据源码和 `--help` 编写。源文件：linuxenv_init/docs/man，用 docs/build.sh 生成。

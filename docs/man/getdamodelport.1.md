# getdamodelport(1)

## 名称

getdamodelport

## 用法

```
getdamodelport
```

## 说明

从 `~/.ssh/config` 读出主机 `damodel` 的 `Port`，打印出来。

## 选项

无。

## 例子

```
ssh -p $(getdamodelport) user@host
```

## 相关文件

`~/.ssh/config`

## 注意与待确认

- 依赖 Python 包 `sshconf`；shebang 是 `python3`。
- 本机 python3 已装 `sshconf`（`import sshconf` 成功）。

## 来源

只在 `~/Applications/bin/getdamodelport`，没有找到 git 仓库副本（据 morning-update 的注释，此目录在两台 Mac 之间同步，但不在版本管理中）。

---
草稿，General Maintainer 2026-12-07，根据源码和 `--help` 编写。源文件：linuxenv_init/docs/man，用 docs/build.sh 生成。

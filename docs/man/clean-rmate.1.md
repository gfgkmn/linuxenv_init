# clean-rmate(1)

## 名称

clean-rmate

## 用法

```
clean-rmate [host]
clean-rmate --help
```

## 说明

修复坏掉的 rmate 隧道：找到 TRAMP 为该主机开的 ControlMaster 套接字（`~/.ssh/tramp-%r@%h:%p`），让它退出或删除；检查本机 Emacs 的 rmate-server 是否在 52698 端口监听；再开一条新 SSH 连接，用 `nc` 测试隧道端到端是否通。

## 选项

`host`：`~/.ssh/config` 中的主机名，默认 `xiyun2`。
`-h`, `--help`：显示用法。

## 例子

```
clean-rmate damodel
```

## 相关文件

`~/.ssh/config`（经 `ssh -G` 读取）、`~/.ssh/tramp-*` 套接字

## 注意与待确认

- 退出码：0 正常；1 未知主机或 Emacs 没在监听；2 隧道通了但 Emacs 没有响应；3 隧道测试失败。
- 2026-12-11 修好：最后一条提示以前写成 `$jj{RMATE_PORT}`，在 `set -u` 下会出错退出。

## 来源

只在 `~/Applications/bin/clean-rmate`，没有找到 git 仓库副本（据 morning-update 的注释，此目录在两台 Mac 之间同步，但不在版本管理中）。

---
草稿，General Maintainer 2026-12-07，根据源码和 `--help` 编写。源文件：linuxenv_init/docs/man，用 docs/build.sh 生成。

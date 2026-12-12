# claude(1)

## 名称

claude

## 用法

```
claude [claude-code 的全部参数]
```

## 说明

Claude Code 的包装脚本。若 `SSH_CONNECTION` 为空，就设成本机回环值（`127.0.0.1 0 127.0.0.1 22`），然后把全部参数交给 `~/.local/bin/claude`。它排在 PATH 中 `~/.local/bin` 之前，所以平时敲 `claude` 用的是它。

## 选项

没有自己的选项，参数原样传给 Claude Code。

## 例子

```
claude --resume
```

## 相关文件

`/Users/fhqgqj/.local/bin/claude`（写死的绝对路径）

## 注意与待确认

- 待确认：为什么要伪造 `SSH_CONNECTION`。从脚本看，是为了让 Claude Code 以为自己在 SSH 会话里（可能影响剪贴板或浏览器登录方式），但脚本里没写原因。
- 路径写死为 `/Users/fhqgqj`，同步到 MacBook Pro（用户 gfgkmn）就会失效。

## 来源

只在 `~/Applications/bin/claude`，没有找到 git 仓库副本（据 morning-update 的注释，此目录在两台 Mac 之间同步，但不在版本管理中）。

---
草稿，General Maintainer 2026-12-07，根据源码和 `--help` 编写。源文件：linuxenv_init/docs/man，用 docs/build.sh 生成。

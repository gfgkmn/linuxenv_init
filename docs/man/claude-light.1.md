# claude-light(1)

## 名称

claude-light

## 用法

```
claude-light [claude-code 的全部参数]
```

## 说明

用浅色色盲友好主题（`light-daltonized`）启动 Claude Code：先把 `~/.claude.json` 的 `theme` 改掉，后台启动 claude，1 秒后把主题改回原值，然后等待 claude 退出。

## 选项

没有自己的选项，参数原样传给 Claude Code。

## 例子

```
claude-light --resume
```

## 相关文件

`~/.claude.json`（读写 `theme` 字段）、`/Users/fhqgqj/.local/bin/claude`

## 注意与待确认

- 用 `python3`，不是本机约定的 `python`。
- `~/.claude.json` 会整个重写（`indent=2`），如果与另一个 Claude 进程同时写，可能丢掉对方的改动。
- 若原来没有 `theme` 字段，主题不会被改回。

## 来源

只在 `~/Applications/bin/claude-light`，没有找到 git 仓库副本（据 morning-update 的注释，此目录在两台 Mac 之间同步，但不在版本管理中）。

---
草稿，General Maintainer 2026-12-07，根据源码和 `--help` 编写。源文件：linuxenv_init/docs/man，用 docs/build.sh 生成。

# telegram-fix(1)

## 名称

telegram-fix

## 用法

```
telegram-fix
```

## 说明

诊断并修复 Claude Code Telegram channel 的配对：用 getMe 检查 bot token 是否有效；显示 access.json 的策略、已授权用户、待配对数（文件不存在就创建默认的）；清除过期的 pending；数一数有几个 telegram channel 进程在跑（多于 1 个会导致 409 冲突）。

## 选项

无。

## 例子

```
telegram-fix
```

## 相关文件

`~/.claude/channels/telegram/.env`（读 token）、`~/.claude/channels/telegram/access.json`（读写）

## 注意与待确认

- 用法注释里写的是旧路径 `~/.claude/channels/telegram/fix-pairing.sh`。
- 会把 token 放进 curl 的 URL，所以在 `ps` 里能短暂看到。
- 2026-12-11 修好：以前 access.json 不存在时，第 3 步会因 `set -u` 出错退出。

## 来源

只在 `~/Applications/bin/telegram-fix`，没有找到 git 仓库副本（据 morning-update 的注释，此目录在两台 Mac 之间同步，但不在版本管理中）。

---
草稿，General Maintainer 2026-12-07，根据源码和 `--help` 编写。源文件：linuxenv_init/docs/man，用 docs/build.sh 生成。

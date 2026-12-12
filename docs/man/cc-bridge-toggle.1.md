# cc-bridge-toggle(1)

## 名称

cc-bridge-toggle

## 用法

```
cc-bridge-toggle [UUID]
```

## 说明

对当前 Claude Code 会话打开或关闭 Emacs cc-bridge 钩子：把会话 UUID 加入或移出 `~/.claude/cc-bridge-disabled-uuids`。在列表里的会话，权限提示由 Claude Code 自己的界面处理。与 Emacs 的 `M-x claude-code-bridge-toggle-session-hooks` 改的是同一个文件。

## 选项

`UUID`：指定会话。不给时依次这样找：从父进程链找 `~/.claude/sessions/<PID>.json`；再找 `~/.claude/cc-state/*.json` 中 cwd 与 `$PWD` 或 `$CLAUDE_PROJECT_DIR` 相同的最新一个；都找不到就报错。

## 例子

```
!cc-bridge-toggle        # 在 Claude Code 里
cc-bridge-toggle 1234abcd-...
```

## 相关文件

`~/.claude/cc-bridge-disabled-uuids`、`~/.claude/sessions/`、`~/.claude/cc-state/`

## 注意与待确认

- 另有 skill `/cc-bridge-toggle`。

## 来源

`~/Applications/claude-code-bridge/bin/cc-bridge-toggle`

---
草稿，General Maintainer 2026-12-07，根据源码和 `--help` 编写。源文件：linuxenv_init/docs/man，用 docs/build.sh 生成。

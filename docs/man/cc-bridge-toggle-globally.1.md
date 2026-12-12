# cc-bridge-toggle-globally(1)

## 名称

cc-bridge-toggle-globally

## 用法

```
cc-bridge-toggle-globally
```

## 说明

开关 cc-bridge 的全局总开关：创建或删除 `~/.claude/cc-bridge-disabled-globally`。这个文件存在时，所有会话的所有钩子事件都直接放行，不经过 Emacs；PreToolUse 返回 `defer`，由 Claude Code 自己的界面处理权限。

## 选项

无。

## 例子

```
cc-bridge-toggle-globally
```

## 相关文件

`~/.claude/cc-bridge-disabled-globally`

## 注意与待确认

- 与 `M-x claude-code-bridge-toggle-bridge-globally` 和 `/cc-bridge-toggle-globally` 等效。

## 来源

`~/Applications/claude-code-bridge/bin/cc-bridge-toggle-globally`

---
草稿，General Maintainer 2026-12-07，根据源码和 `--help` 编写。源文件：linuxenv_init/docs/man，用 docs/build.sh 生成。

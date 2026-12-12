# emacsclient-iterm(1)

## 名称

emacsclient-iterm

## 用法

```
emacsclient-iterm [emacsclient 参数]
```

## 说明

代替 `emacsclient -c` 作为 `EDITOR`：先记下当前 iTerm2 会话 ID（`$ITERM_SESSION_ID`），等 Emacs 窗口关闭后，用 AppleScript 让 iTerm2 回到原来的那个窗格。

## 选项

参数原样传给 `emacsclient -c`。退出码与 emacsclient 相同。

## 例子

```
export EDITOR=emacsclient-iterm
git commit
```

## 相关文件

无。

## 注意与待确认

- 不在 iTerm2 里、或不在 macOS 上时，只运行 emacsclient，不切换焦点。

## 来源

只在 `~/Applications/bin/emacsclient-iterm`，没有找到 git 仓库副本（据 morning-update 的注释，此目录在两台 Mac 之间同步，但不在版本管理中）。

---
草稿，General Maintainer 2026-12-07，根据源码和 `--help` 编写。源文件：linuxenv_init/docs/man，用 docs/build.sh 生成。

# morning-update(1)

## 名称

morning-update

## 用法

```
morning-update [--all] [--local] [--dry-run] [--only STEP] [--skip STEP] [--yes]
```

## 说明

登录后的例行更新，同时在本机和另一台 Mac 上运行（MacBook Pro 和 Mac mini 互为对方）。
1. system：`softwareupdate` 只列出可用更新，然后 `mas`、`brew` 升级，再重新链接默认 python。
2. doom：升级 Doom Emacs（官方仓库；用 stash/pop 保住本地补丁）。
3. repos（只在 `--all` 时）：同步 `~/.config/doom`、linuxenv_init、claude-code-bridge（并运行 install.sh）、iterm2。
在 tmux 里时，另一台 Mac 会有自己的窗格，可以回答提示；不在 tmux 里时，它在后台带 `--yes` 运行，结束时显示它的日志。

## 选项

`-a`, `--all`：也做第 3 步。
`-l`, `--local`：只在本机做。
`-n`, `--dry-run`：只显示要运行的命令。
`--only STEP`、`--skip STEP`：STEP 为 system、doom、repos；`--only repos` 隐含 `--all`。
`-y`, `--yes`：不提问，用默认答案。
`-h`, `--help`：显示文件头的说明。

## 例子

```
morning-update --dry-run
morning-update --only doom --local
```

## 相关文件

`~/.config/doom`、`~/Applications/linuxenv_init`、`~/Applications/claude-code-bridge`；ssh 主机 `macbook` 和 `macmini`。

## 注意与待确认

- 会比较两台 Mac 上本脚本的 `shasum`：不一致（同步未完成）或连不上时，只在本机运行，并在汇总里记一条警告。
- CleanMyMac 和 Pearcleaner 故意不调用（它们没有可用的命令行）。
- 传给另一台 Mac 的参数只允许字母、数字和 `-`。

## 来源

只在 `~/Applications/bin/morning-update`，没有找到 git 仓库副本（据 morning-update 的注释，此目录在两台 Mac 之间同步，但不在版本管理中）。

---
草稿，General Maintainer 2026-12-07，根据源码和 `--help` 编写。源文件：linuxenv_init/docs/man，用 docs/build.sh 生成。

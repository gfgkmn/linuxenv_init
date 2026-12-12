# cc-bridge-worker(1)

## 名称

cc-bridge-worker

## 用法

```
cc-bridge-worker start (--task TEXT | --task-file FILE) [--agent claude|codex] [--model NAME] [--level low|normal|high] [--dir FOLDER] [--worktree] [--name NAME] [--domain HOST]... [--allow PATTERN]... [--role worker|thinker]
cc-bridge-worker send ID (--text TEXT | --file FILE)
cc-bridge-worker read ID [--screen]
cc-bridge-worker list [--all]
cc-bridge-worker stop ID
cc-bridge-worker diff ID
cc-bridge-worker commit ID --message TEXT --file PATH [--file PATH]...
```

## 说明

通过 claude-code-bridge 启动、指挥、读取、停止 worker（另一个 Agent 会话）。`start` 只能在 Agent 会话的 shell 里运行（要有 `CLAUDE_CODE_SESSION_ID` 或 `CODEX_SESSION_ID`）。worker 一轮结束时，它的报告会作为提示送回发起的会话；所以 start 之后应该结束自己这一轮，不要轮询。

## 选项

`--level`：信任等级，默认 low，不能高于自己。
`--domain`：允许访问的主机，只能是用户名单里的。
`--allow`：预先声明的命令模式，在沙箱内免询问运行。
`--role`：`worker` 执行任务，`thinker` 只读、思考、报告。
`--worktree`：给它一个独立的 git worktree，分支名 `worker/ID`。
`--dir`：它的工作目录。
`send`：下一条提示。`read`：记录和最近的报告；`--screen` 看它现在的终端。`list`：自己启动的 worker；`--all` 看全部。`stop`：结束它（有内容的 worktree 会保留）。`diff`：worktree 的状态、需要留意的文件、完整补丁。`commit`：只提交列出的文件，提交在它的分支上。

## 例子

```
cc-bridge-worker start --task-file brief.md --worktree --level low
cc-bridge-worker diff w3
```

## 相关文件

需要 `jq`；与 Emacs 的 `claude-code-bridge-worker.el` 通信。

## 注意与待确认

- 被拒绝时打印 `error: ...`，退出码 1；未知命令退出码 2。

## 来源

`~/Applications/claude-code-bridge/tools/cc-bridge-worker`

---
草稿，General Maintainer 2026-12-07，根据源码和 `--help` 编写。源文件：linuxenv_init/docs/man，用 docs/build.sh 生成。

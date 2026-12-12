# session.py(1)

## 名称

session.py

## 用法

```
session.py [browse|delete|list|sessions|stats|table|rename|search|view|migrate|export|import|repair|resume] ...
```

## 说明

管理 Claude Code 的会话：浏览、删除、重命名、搜索、迁移、导出、导入。

## 选项

`browse`：fzf 交互浏览（默认）。
`delete`：按条件删除会话。
`list`：列出全部项目和路径状态。
`sessions`：列出某个项目的会话。
`stats`：统计。
`table`：非交互表格。
`rename`：设标题。
`search`：全字段搜索。
`view`：渲染成 HTML，在 Chrome 中打开。
`migrate`：文件夹移动后迁移会话。
`export`、`import`：打包成 .tar.gz，或解包并改写路径。
`repair`：查找并修复孤立的会话。
`resume`：登记到 history.jsonl，供 `claude --resume` 使用。
（`rename-interactive`、`preview`、`fzf-lines` 供内部使用。）每个子命令的选项见 `session.py <子命令> --help`。

## 例子

```
session.py migrate ~/old/path ~/new/path
session.py stats
```

## 相关文件

`~/.claude/projects/`、`~/.claude/history.jsonl`

## 注意与待确认

- 本页只根据 `--help` 写，子命令的选项没有展开。

## 来源

`~/Applications/linuxenv_init/claude-config/scripts/session.py`（经 `~/Applications/bin/session.py` 链接）

---
草稿，General Maintainer 2026-12-07，根据源码和 `--help` 编写。源文件：linuxenv_init/docs/man，用 docs/build.sh 生成。

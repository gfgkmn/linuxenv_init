# ithoughts-tool(1)

## 名称

ithoughts-tool

## 用法

```
ithoughts-tool [--file MAP.itmz] read | write [JSON] | path
ithoughts-tool [--file MAP.itmz] create FILE [ROOT_TEXT]
ithoughts-tool [--file MAP.itmz] get UUID | find PATTERN
ithoughts-tool [--file MAP.itmz] update UUID JSON | add PARENT_UUID JSON
ithoughts-tool [--file MAP.itmz] delete UUID | set UUID FIELD VALUE
ithoughts-tool [--file MAP.itmz] latex [--all] [--server URL]
ithoughts-tool latex-server [--port PORT]
```

## 说明

给 Agent 用的 iThoughtsX 思维导图编辑工具。`.itmz` 是 zip，内含 XML；本工具把它转成 JSON 节点树（`text`、`uuid`、其他属性、`note`、`children`）来读写。默认操作 iThoughtsX 当前打开的文档（经 System Events 读窗口的 AXDocument）。

## 选项

`--file PATH`：指定 `.itmz`，不依赖 iThoughtsX 是否在运行。
`read`：打印整棵树（JSON）。
`write [JSON]`：用 JSON（参数或 stdin）整体替换。
`path`：打印当前文档路径。
`create FILE [ROOT_TEXT]`：新建导图，根节点默认 "Central Topic"。
`get UUID`、`find PATTERN`：取节点、按文字找节点。
`update UUID JSON`：改节点；`add PARENT_UUID JSON`：加子节点；`delete UUID`：删节点（不能删根）；`set UUID FIELD VALUE`：改单个字段。
`latex [--all] [--server URL]`：把 `$$...$$` 公式渲染成图片，默认服务 `http://localhost:18088`；不加 `--all` 时跳过已有附件（`att-id`）的节点，加了则全部重新渲染。
`latex-server [--port PORT]`：启动渲染服务，默认端口 18088。

## 例子

```
ithoughts-tool find 预算
ithoughts-tool add 1A2B... '[{"text":"新节点"}]'
```

## 相关文件

`.itmz` 文件；临时目录（`tempfile`）。

## 注意与待确认

- 写操作会改动正在 iThoughtsX 中打开的文件。待确认：iThoughtsX 是否会自动重新载入，还是会覆盖回去。
- 渲染用 `pdflatex`（服务端调用）。

## 来源

只在 `~/Applications/bin/ithoughts-tool`，没有找到 git 仓库副本（据 morning-update 的注释，此目录在两台 Mac 之间同步，但不在版本管理中）。（`ithoughtsx` skill 用的就是它）

---
草稿，General Maintainer 2026-12-07，根据源码和 `--help` 编写。源文件：linuxenv_init/docs/man，用 docs/build.sh 生成。

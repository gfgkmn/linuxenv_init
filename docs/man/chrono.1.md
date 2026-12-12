# chrono(1)

## 名称

chrono

## 用法

```
chrono [now|entries|day|projects|summary|tags|articles|rules|activity|gaps|start|stop|switch|note|record|snap|...] [options]
```

## 说明

供机器使用的 Timing / Chronovigil 时间记录访问工具。只读地读取 app 的本地存储，并通过 app 的深链控制计时。输出到管道时是 JSON，输出到终端时是表格。`chrono schema` 给出稳定的数据结构。时间用 ISO-8601，时长用整数秒。

## 选项

子命令（节选自 `chrono --help`）：`now`（默认）、`entries`、`day`、`projects`、`summary`、`tags`/`lenses`、`articles`、`rules`、`activity`、`gaps`、`start`、`stop`、`switch`、`note`、`record`、`snap` 等。各子命令的选项见 `chrono <子命令> --help`。
退出码：0 正常，2 无数据，3 app 没在运行，4 存储不可用，5 参数错误。

## 例子

```
chrono day
chrono entries --json | jq .
```

## 相关文件

group.gfgkmn.chronovigil 容器中的 SwiftData 存储（见 Chronovigil Developer 的报告）。

## 注意与待确认

- 维护者是 Chronovigil Developer；它自己会描述自己（`chrono schema`），本页只是索引。
- 待确认：例子中的 `--json` 选项是否存在（我没有核对）。

## 来源

Chronovigil 项目（gfgkmn 的 app），装在 `~/.local/bin/chrono`。源码仓库的路径待确认。

---
草稿，General Maintainer 2026-12-07，根据源码和 `--help` 编写。源文件：linuxenv_init/docs/man，用 docs/build.sh 生成。

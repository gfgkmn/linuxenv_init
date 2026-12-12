# display_gpu_info(1)

## 名称

display_gpu_info

## 用法

```
display_gpu_info
```

## 说明

在装有 NVIDIA 显卡的机器上，列出每个占用 GPU 的进程（GPU 序号、PID、用户、父 PID、命令前 50 个字符），再按卡汇总：使用者、显存占用和总量、利用率、空闲或占用。

## 选项

无。

## 例子

```
ssh damodel display_gpu_info
```

## 相关文件

依赖 `nvidia-smi`、`ps`。

## 注意与待确认

- Mac 上没有 `nvidia-smi`，只在 Linux 训练机上有用。

## 来源

`~/Applications/linuxenv_init/bin/display_gpu_info`（与 `~/Applications/bin` 中的副本内容相同）

---
草稿，General Maintainer 2026-12-07，根据源码和 `--help` 编写。源文件：linuxenv_init/docs/man，用 docs/build.sh 生成。

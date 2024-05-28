![hust](./images/hustcwhole.png)

# 基于框内核架构的 Rust OS 实践与创新

- 赛题：[proj306-Rust-OS-for-Framekernel-Architecture](https://github.com/oscomp/proj306-Rust-OS-for-Framekernel-Architecture?tab=readme-ov-file)
- 队名：HUSTer
- 团队成员：王振辰、张文达、李紫沂
- 指导教师：李志
- 参赛学校：华中科技大学

# 项目说明

- 初赛文档：
- 演示视频：

# 项目简介

[星绽Kernel](https://asterinas.github.io/book/kernel/index.html) 是一个高效、安全、通用的 OS 内核，基于 Rust 语言和 [框内核架构](https://asterinas.github.io/book/kernel/the-framekernel-architecture.html) 架构，提供 Linux ABI；[runc](https://github.com/opencontainers/runc) 是根据 OCI 规范生成和运行容器的 CLI 工具。我们的最终目标是拓展星绽 Kernel，给星绽 Kernel 增加 namespace 和 cgroup 等 容器技术必要的 Linux 支持，最终在星绽 Kernel 中成功运行 runc 容器运行时。  
基于以上目标，我们将项目拆分成下面几个子目标，我们需要在项目中完成以下功能：

| 目标编号 | 目标内容                             | 目标描述                                                      |     |
| ---- | -------------------------------- | --------------------------------------------------------- | --- |
| 1    | 拓展虚拟文件系统                         | 解决星绽中路径名查找错误和目录树位置确定歧义两个问题                                |     |
| 2    | 实现 Mount Namespace               | 完成对容器文件系统的隔离                                              |     |
| 3    | 实现 UTS Namespace 和 NET Namespace | 完成对容器主机信息和网络资源的隔离                                         |     |
| 4    | runc 必需系统调用实现                    | runc 运行一个最简单的 hello world 程序需要 90 多个系统调用，还有 20 多个系统调用没有实现 |     |
| 5    | 实现 cgroup 文件系统                   | 完成对容器资源的限制、优先级控制以及资源监控和统计                                 |     |

完成情况如下  

| 目标编号 | 完成情况  | 描述                                                                 |
| ---- | ----- | ------------------------------------------------------------------ |
| 1    | 已完成   | 在保证安全性与性能的同时，重新设计了星绽 Kernel 虚拟文件系统的数据结构，成功解决了路径名查找错误和目录树位置确定歧义两个问题 |
| 2    | 已完成   | 实现了 mount 和 umount 系统调用，以及 Mount Namespace，经过测试成功隔离了进程的文件系统视图      |
| 3    | 已完成   | 实现了 UTS Namespace 和 NET Namespace，经过测试成功隔离了进程的主机信息和网络资源            |
| 4    | 已完成   | 实现了 runc 所需且星绽未实现的 20 多个系统调用，并添加了测试用例                              |
| 5    | 已基本完成 | 已完成对 sysfs 文件系统和 cgroup 文件系统的设计                                    |

# 构建和测试项目

## 项目构建

- 准备一台安装了 Docker 的、x86-64 架构的 Linux 机器。  
- 运行一个作为开发环境的 Docker 容器。

```shell
docker run -it --privileged --network=host --device=/dev/kvm -v ./asterinas:/root/asterinas asterinas/asterinas:0.4.2
```

- 在容器内，进入项目文件夹构建并运行星绽。

```shell
make build
make run
```

## 项目测试

对于我们实现的功能进行测试

### Namespace 隔离测试

我们分别对实现的三个 namespace 确定了三个场景，并进行了隔离效果测试，具体可见初赛文档。

### 系统调用测试

我们使用了 [gVisor](https://github.com/google/gvisor) 项目中的 [系统调用测试](https://github.com/google/gvisor/tree/master/test/syscalls/linux)，在 `asterinas\regression\syscall_test\Makefile` 中加入对应的测试名即可。  
运行以下命令在星绽上构建并测试

```shell
make run AUTO_TEST=syscall
```

以交互方式测试：可以在构建星绽之后，在交互式 shell 中运行以下脚本启动系统调用测试  

```shell
/opt/syscall_test/run_syscall_test.sh
```

对于 gVisor 项目中没有的系统调用测试，我们编写了测试用例，在 `asterinas/regression/apps` 文件夹中可见。  
运行以下命令构建并测试

```shell
make run AUTO_TEST=regression
```

以交互方式测试：可以在构建星绽之后，在交互式 shell 中进入/regression 文件夹运行对应的测试，比如：

```shell
/regression/run_regression_test.sh 
```

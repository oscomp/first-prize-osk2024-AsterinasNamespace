![hust](./images/hustcwhole.png)

# 基于框内核架构的 Rust OS 实践与创新

- 赛题：[proj306-Rust-OS-for-Framekernel-Architecture](https://github.com/oscomp/proj306-Rust-OS-for-Framekernel-Architecture?tab=readme-ov-file)
- 队名：HUSTer
- 团队成员：王振辰、张文达、李紫沂
- 指导教师：李志
- 参赛学校：华中科技大学

# 项目说明

- 初赛文档:[初赛文档](./初赛报告.pdf)
- 演示视频:[视频网盘链接](https://pan.quark.cn/s/566826f161c7)

# 项目简介

[星绽Kernel](https://asterinas.github.io/book/kernel/index.html) 是一个高效、安全、通用的 OS 内核，基于 Rust 语言和 [框内核架构](https://asterinas.github.io/book/kernel/the-framekernel-architecture.html) 架构，提供 Linux ABI；[runc](https://github.com/opencontainers/runc) 是根据 OCI 规范生成和运行容器的 CLI 工具。我们的最终目标是拓展星绽 Kernel，给星绽 Kernel 增加 namespace 和 cgroup 等 容器技术必要的 Linux 支持，最终在星绽 Kernel 中成功运行 runc 容器运行时。  
基于以上目标，我们将项目拆分成下面几个子目标，我们需要在项目中完成以下功能：

注意：下面的内容是建议内容，不要求必须全部完成。选择本项目的同学也可与导师联系，提出自己的新想法，如导师认可，可加入预期目标。

| 目标编号 | 目标内容                             | 目标描述                                                      |
| ---- | -------------------------------- | --------------------------------------------------------- |
| 1    | 拓展虚拟文件系统                         | 解决星绽中路径名查找错误和目录树位置确定歧义两个问题                                |
| 2    | 实现 Mount Namespace               | 完成对容器文件系统的隔离                                              |
| 3    | 实现 UTS Namespace 和 NET Namespace | 完成对容器主机信息和网络资源的隔离                                         |
| 4    | runc 必需系统调用实现                    | runc 运行一个最简单的 hello world 程序需要 90 多个系统调用，还有 20 多个系统调用没有实现 |
| 5    | 实现 cgroup 文件系统                   | 完成对容器资源的限制、优先级控制以及资源监控和统计                                 |

完成情况如下  

| 目标编号 | 完成情况  | 描述                                                                 |
| ---- | ----- | ------------------------------------------------------------------ |
| 1    | 已完成   | 在保证安全性与性能的同时，重新设计了星绽 Kernel 虚拟文件系统的数据结构，成功解决了路径名查找错误和目录树位置确定歧义两个问题。 |
| 2    | 已完成   | 实现了 mount 和 umount 系统调用，以及 Mount Namespace，经过测试成功隔离了进程的文件系统视图      |
| 3    | 已完成   | 实现了 UTS Namespace 和 NET Namespace，经过测试成功隔离了进程的主机信息和网络资源            |
| 4    | 已完成   | 实现了 runc 所需且星绽未实现的 20 多个系统调用，并添加了测试用例                              |
| 5    | 已基本完成 | 已完成对 sysfs 文件系统和 cgroup 文件系统的设计                                    |

项目的具体设计与实现可见[初赛文档](./初赛报告.pdf)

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

我们分别对实现的三个 namespace 确定了三个场景，并进行了隔离效果测试，具体可见[初赛文档](./初赛报告.pdf)。

### 系统调用测试

我们使用了 [gVisor](https://github.com/google/gvisor) 项目中的 [系统调用测试](https://github.com/google/gvisor/tree/master/test/syscalls/linux)，在 `asterinas\regression\syscall_test\Makefile` 中加入对应的测试名即可。  
运行以下命令在星绽上构建并测试

```shell
make run AUTO_TEST=syscall
```

以交互方式测试：可以在构建星绽之后，在交互式 shell 中运行以下脚本启动系统调用测试，如下:

```shell
/opt/syscall_test/run_syscall_test.sh
```

对于 gVisor 项目中没有的系统调用测试，我们编写了测试用例，在 `asterinas/regression/apps` 文件夹中可见。  
运行以下命令构建并测试

```shell
make run AUTO_TEST=regression
```

以交互方式测试：可以在构建星绽之后，在交互式 shell 中进入/regression 文件夹运行对应的测试，如下:

```shell
/regression/run_regression_test.sh 
```

具体测试方法与测试结果可见[初赛文档](./初赛报告.pdf)和[视频网盘链接](https://pan.quark.cn/s/566826f161c7)。

# 碰到的问题与解决方法

**问题一：runc功能复杂，如何确定运行runc所需的最小功能集？**

解决方法：修改runc配置文件config.json，运行一个简单的"Hello World"程序。在运行程序时，使用strace工具跟踪所有执行的系统调用。通过strace输出的结果，分析每个系统调用及其参数，以确定runc运行该程序所依赖的全部功能，从而确定runc运行此程序所需的最少功能集。

**问题二：虚拟文件系统在系统中至关重要，如何在保证可读性的同时，减少代码的修改？**

解决方法：首先，我们对 `Dentry` 结构体进行了重构，将原有的 `Dentry` 结构体更名为 `Dentry_` ，并将其作为新Dentry结构体的一个内嵌结构。这一改动使得新 `Dentry` 结构体能够继承原有 `Dentry_` 的方法，从而确保了代码的向后兼容性。通过这种方式，其他依赖于原始 `Dentry` 结构体的用户无需修改他们的代码，因为新结构体保持了相同的接口。此外，我们还将 `Dentry` `、Dentry_` 和 `MountNode` 这三个紧密耦合的结构体提取到了一个独立的 path 模块中。这一举措不仅提升了代码的可读性，还增强了安全性和性能。模块化的设计使得各个组件之间的接口更加清晰，同时也便于未来的扩展和维护。

# 比赛收获

在参赛过程中，我们一方面加深了对Rust语言的理解，另一方面我们对容器也有了更深的理解。

项目开发过程中，我们广泛查阅了相关资料，同时也面临了一系列挑战。

在最初设计挂载命名空间（Mount Namespace）时，我们遇到了虚拟文件系统的难题。通过细致的分析，我们逐步揭示了问题的核心——底层数据结构的设计不足。经过不懈的努力，我们最终克服了这一障碍。这一过程不仅锻炼了我们的问题诊断能力，还提升了我们发现问题共性、提炼解决方案的能力。

除此之外，我们还进行了深入的分析，针对runc所需的功能支持进行了详尽的考察。runc作为容器运行时工具，其功能需求繁多且负责，我们一步步精简runc的配置，梳理了runc所必须的最精简的功能需求。
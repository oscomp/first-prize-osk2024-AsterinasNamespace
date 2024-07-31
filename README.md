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

[星绽Kernel](https://asterinas.github.io/book/kernel/index.html) 是一个高效、安全、通用的 OS 内核，基于 Rust 语言和 [框内核架构](https://asterinas.github.io/book/kernel/the-framekernel-architecture.html) 架构，提供 Linux ABI；[runc](https://github.com/opencontainers/runc) 是根据 OCI 规范生成和运行容器的 CLI 工具。星绽正致力于成为虚拟机（VM）的理想来宾操作系统，以及生产环境中虚拟机式裸机服务器的首选主机操作系统。得益于其创新的框架内核架构，Asterinas在内存安全方面提供了强有力的保障。在云原生时代，应用广泛部署在容器中，而runc和Docker等流行的容器运行时依赖于Linux提供的操作系统级隔离。然而，Linux容器容易受到权限提升漏洞的影响。星绽的架构以安全为核心，能够提供更为可靠的操作系统级隔离，这使其成为构建安全容器的理想选择。为了进一步强化这一优势，星绽正在积极扩展其内核功能。

# 赛题目标与完成情况

为了使星绽最终能支持runc等容器运行时，我们的目标是给星绽 Kernel 增加 namespace 和 cgroup 等容器技术必要的 Linux 支持，为支持runc这一运行时底座铺平道路，为星绽Kernel能够运行容器打下坚实基础。
基于以上目标，我们将项目拆分成下面几个子目标，我们需要在项目中完成以下功能：

注意：下面的内容是建议内容，不要求必须全部完成。选择本项目的同学也可与导师联系，提出自己的新想法，如导师认可，可加入预期目标。

| 目标编号 | 目标内容                            | 目标描述                                                                                                                      |
| -------- | ----------------------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| 1        | 拓展虚拟文件系统                    | 解决星绽的虚拟文件系统存在的路径名查找错误和目录树位置确定歧义两个问题                                                        |
| 2        | 实现 Mount Namespace                | 完成对容器文件系统的隔离                                                                                                      |
| 3        | 实现 UTS Namespace 和 NET Namespace | 完成对容器主机信息和网络资源的隔离                                                                                            |
| 4        | runc 必需系统调用实现               | runc 运行一个最简单的 hello world 程序需要 90 多个系统调用，星绽中已实现大多数系统调用，<br />但是还有20 多个系统调用没有实现 |
| 5        | proc文件系统的设计与实现            | proc文件系统是内核提供给用户层的接口                                                                                          |

完成情况如下

| 目标编号 | 完成情况 | 描述                                                                                                                           |
| -------- | -------- | ------------------------------------------------------------------------------------------------------------------------------ |
| 1        | 已完成   | 在保证安全性与性能的同时，重新设计了星绽 Kernel 虚拟文件系统的数据结构，成功解决了路径名查找错误和目录树位置确定歧义两个问题。 |
| 2        | 已完成   | 实现了 mount 和 umount 系统调用，以及 Mount Namespace，经过测试成功隔离了进程的文件系统视图                                    |
| 3        | 已完成   | 实现了 UTS Namespace 和 NET Namespace，经过测试成功隔离了进程的主机信息和网络资源                                              |
| 4        | 已完成   | 实现了 runc 所需且星绽未实现的 20 多个系统调用，并添加了测试用例                                                               |
| 5        | 已完成   | 实现了 proc 文件系统，并且添加了 7 个文件条目                                                                                  |

项目的具体设计与实现可见[初赛文档](./初赛报告.pdf)

# 主要工作与创新点

**完成赛题基本要求**：完成了对容器化功能的基本支持，包括三个Namespace、二十多个系统调用 、procfs文件系统的设计与实现。除此之外还解决了容器虚拟文件系统的问题、加入了/dev/null等特殊文件、完成了对sysfs与cgroup的设计。

**代码贡献**：我们完成了大量编码工作，并且大部分代码已合并进星绽项目主线。

**创新点**：

1. **更完善的虚拟文件系统**：针对星绽中存在的路径名查找错误问题，我们重新设计了虚拟文件系统，不仅完善了星绽的功能性，并且提高了安全性。
2. **更统一的网络资源管理**：对于Linux中网络命名空间存在的问题：命名空间支持不完整和检查不完整，我们实现了更统一的网络资源管理，并且在此基础上实现了网络命名空间，提供网络资源的隔离。
3. **零成本的访问控制原则**：我们充分利用了Rust语言的特性，在编译阶段就对敏感代码的使用进行了严格的限制，从而避免了潜在的误用风险。对虚拟文件系统以及capabilities的设计我们都应用了此原则。

# 构建和测试项目

## 项目构建

- 准备一台安装了 Docker 的、x86-64 架构的 Linux 机器。
- 运行一个作为开发环境的 Docker 容器。

```shell
docker run -it --privileged --network=host --device=/dev/kvm -v $(pwd)/asterinas:/root/asterinas asterinas/asterinas:0.6.2
```

- 在容器内，进入项目文件夹构建并运行星绽。

```shell
make build
make run
```

## 项目测试

对于我们实现的功能进行测试

### Namespace 隔离测试

我们分别对实现的三个 namespace 确定了三个场景，并进行了隔离效果测试。

#### 场景一：Mount Namespace

Mount Namespace隔离文件系统视图，因此我们测试了对 `mount` 和 `umount` 操作的隔离效果，考虑具体的场景如下：

```shell
make run #启动系统
ls #查看根目录初始状态
unshare -m #创建一个新的Mount Namespace，并创建一个新进程
mkdir mnt #创建挂载点目录
ls mnt #查看mnt目录状态
ls ext2 #查看ext2目录状态
mount -t ext2 vext2 mnt #挂载新的ext2文件系统
umount ext2 #卸载旧的ext2文件系统
ls mnt #查看新的ext2文件系统状态
ls ext2 #查看旧的ext2文件系统状态
exit #返回原进程
ls mnt #查看mnt目录状态
ls ext2 #查看ext2目录状态
```

测试结果如下图所示

![mntns](./images/mntns.png)

在对星绽Kernel的Mount Namespace功能进行测试时，我们首先启动系统并使用 `ls` 命令查看根目录的初始状态，确保对系统根目录下的文件和目录布局有一个清晰的认识。随后，我们执行 `unshare -m` 命令创建一个新的Mount Namespace，并且将现有进程的Mount Namespace修改为此Mount Namespace，然后clone一个新的进程，并继承Mount Namespace，确保该进程与系统其他部分的文件系统隔离。在新进程中，我们创建了一个名为mnt的目录作为挂载点，并使用 `ls mnt` 命令检查该目录在未挂载任何文件系统时为空，符合预期。接着，我们通过 `ls ext2` 命令查看ext2文件系统目录的状态，由于新进程继承了父进程的 `struct MountNode` 树，我们能够看到ext2文件系统下的内容。在 `mnt` 目录下，我们挂载了 ext2 文件系统，然后使用 `umount` 命令卸载了旧的ext2文件系统。再次执行 `ls mnt` 和 `ls ext2`命令，我们观察到ext2目录下的内容已经消失，而mnt目录现在显示了新挂载的ext2文件系统中的内容，这验证了挂载和卸载操作的正确性。最后，通过 `exit` 命令返回到原进程后，我们再次使用 `ls mnt` 和 `ls ext2` 命令检查目录状态，确认原进程的目录未受任何影响，这进一步证明了Mount Namespace隔离机制的有效性。

#### 场景二：UTS Namespace

UTS Namespace隔离了主机名，因此测试了对 `sethostname` 系统调用的隔离效果，考虑具体的场景如下：

```shell
make run #启动系统
hostname #查看主机名
unshare -u #创建一个新的UTS Namespace，并创建一个新的进程}
hostname #查看主机名
hostname #new\_hostname 设置新的主机名
hostname #查看主机名
exit #返回原进程
hostname #查看主机名
```

测试结果如下图所示：

![utsns](./images/utsns.png)

对星绽Kernel的UTS Namespace功能进行测试，开始时，系统启动后我们利用 `hostname` 命令检查了当前的主机名，以获得系统初始状态的参考信息。接下来，我们执行了 `unshare -u `命令，成功创建了一个新的UTS Namespace，并且将当前进程的UTS Namespace更改为此新创建的UTS Namespace。在新的UTS Namespace中，我们再次使用 `hostname` 命令，发现显示的主机名与之前的一致，因为我们将对应得struct UtsName也复制了。随后，我们通过 `hostname` `new\_hostname` 命令为当前UTS Namespace设置了一个新的主机名。再次执行 `hostname` 命令，我们观察到主机名已经成功更新为新的值。最后，通过执行 `exit` 命令退出当前的UTS Namespace，我们返回到了原始的进程环境。此时再次使用 `hostname` 命令，我们确认原始UTS Namespace中的主机名保持不变，没有受到子Namespace中更改的影响。

#### 场景三：Network Namespace

```启动系统}
/test/network/tcp\_server \&
unshare -n #创建一个新的NET Namespace，并创建一个新的进程
/test/network/tcp\_client
/test/network/tcp\_server \&
/test/network/tcp\_client
exit #返回原进程
/test/network/tcp\_client
```

测试结果如下图所示：

![img](./images/netns.png)

对星绽Kernel的NET Namespace功能进行测试，启动系统后，系统进入初始状态，所有进程都在默认的网络命名空间中。然后运行第一个TCP服务器程序 `tcp_server`，第一个服务器在默认的网络命名空间中运行，并绑定到一个IP地址和端口。使用 `unshare -n` 创建一个新的网络命名空间，并启动一个新的进程。此进程及其子进程将拥有独立的网络栈。在新的网络命名空间中运行第一个TCP客户端程序。由于这是一个全新的网络命名空间，默认情况下它没有任何配置。客户端将无法直接与默认命名空间中的服务器通信，因为它们在不同的网络命名空间中。因此第一个客户端程序与第一个服务器程序无法通信。之后我们在新的网络命名空间中继续运行第二个服务器程序与第二个客户端程序，此时由于第二个服务器程序和第二个客户端程序都处于新的网络命名空间中，因此它们可以通信。

### 系统调用测试

我们使用了 [gVisor](https://github.com/google/gvisor) 项目中的 [系统调用测试](https://github.com/google/gvisor/tree/master/test/syscalls/linux)，在 `asterinas\test\syscall_test\Makefile` 中加入对应的测试名即可。gVisor项目中的测试如下图所示：

![img](images\gVisor.png)

运行以下命令在星绽上构建并测试

```shell
make run AUTO_TEST=syscall
```

以交互方式测试：可以在构建星绽之后，在交互式 shell 中运行以下脚本启动系统调用测试，如下:

```shell
/opt/syscall_test/run_syscall_test.sh
```

测试结果如下图所示：

![img](images\run_syscall_test.png)

对于 gVisor 项目中没有的系统调用测试，我们编写了测试用例，在 `asterinas\test\apps`文件夹中可见。
运行以下命令构建并测试

```shell
make run AUTO_TEST=test
```

以交互方式测试：可以在构建星绽之后，在交互式 shell 中进入/test文件夹运行对应的测试，如下:

```shell
/test/run_general_test.sh 
```

测试结果如下图所示：

![img](images\run_regression.png)

### proc文件系统

我们设计与实现了proc文件系统，并添加了7个文件条目，因此直接使用文件系统相关系统调用就可以测试其功能性，因此我们直接展示其文件内容。

![img](images\proc.png)

# 碰到的问题与解决方法

**问题一：runc功能复杂，如何确定运行runc所需的最小功能集？**

解决方法：修改 `runc` 配置文件 `config.json`，运行一个简单的"Hello World"程序。在运行程序时，使用 `strace` 工具跟踪所有执行的系统调用。通过 `strace` 输出的结果，分析每个系统调用及其参数，以确定runc运行该程序所依赖的全部功能，从而确定 `runc` 运行此程序所需的最少功能集。

**问题二：虚拟文件系统在系统中至关重要，如何在保证可读性的同时，减少代码的修改？**

解决方法：首先，我们对 `Dentry` 结构体进行了重构，将原有的 `Dentry` 结构体更名为 `Dentry_` ，并将其作为新Dentry结构体的一个内嵌结构。这一改动使得新 `Dentry` 结构体能够继承原有 `Dentry_` 的方法，从而确保了代码的向后兼容性。通过这种方式，其他依赖于原始 `Dentry` 结构体的用户无需修改他们的代码，因为新结构体保持了相同的接口。此外，我们还将 `Dentry` `、Dentry_` 和 `MountNode` 这三个紧密耦合的结构体提取到了一个独立的 path 模块中。这一举措不仅提升了代码的可读性，还增强了安全性和性能。模块化的设计使得各个组件之间的接口更加清晰，同时也便于未来的扩展和维护。

# 比赛收获

在参赛过程中，我们一方面加深了对Rust语言的理解，另一方面我们对容器也有了更深的理解。

项目开发过程中，我们广泛查阅了相关资料，同时也面临了一系列挑战。

在最初设计挂载命名空间（Mount Namespace）时，我们遇到了虚拟文件系统的难题。通过细致的分析，我们逐步揭示了问题的核心——底层数据结构的设计不足。经过不懈的努力，我们最终克服了这一障碍。这一过程不仅锻炼了我们的问题诊断能力，还提升了我们发现问题共性、提炼解决方案的能力。

为了保证星绽实现的容器技术的安全性，我们还调研了许多的Linux容器资料，比如CVE与论文等等，在设计时就注意到Linux的种种问题，并且希望在星绽中利用Rust的特性与框内核架构彻底解决。

除此之外，我们还进行了深入的分析，针对runc所需的功能支持进行了详尽的考察。runc作为容器运行时工具，其功能需求繁多且负责，我们一步步精简runc的配置，梳理了runc所必须的最精简的功能需求。

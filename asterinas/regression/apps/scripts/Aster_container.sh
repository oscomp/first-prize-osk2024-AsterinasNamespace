#!/bin/sh

# SPDX-License-Identifier: MPL-2.0

# 执行 unshare 命令以创建一个新的名字空间
unshare -umn

# 挂载 ext2 文件系统
mount -t ext2 vext2 /mnt

# 切换到挂载点
cd /mnt

# 移除 lost+found 目录
rm -rf lost+found

# 创建 bin 目录
mkdir bin

# 复制 /bin/sh 到 bin 目录
cp /bin/sh /mnt/bin

# 进入 chroot 环境
chroot /mnt

# 设置容器的主机名
sethostname Asterinas_container

#!/bin/sh

# SPDX-License-Identifier: MPL-2.0

# 创建容器目录
mkdir -p /container

# 挂载 ext2 文件系统
mount -t ext2 vext2 /container

# 切换到容器目录
cd /container

# 移除 lost+found 目录
rm -rf lost+found

# 复制主机上的相关目录到容器中
cp -r /bin /container/bin
cp -r /sbin /container/sbin
cp -r /lib /container/lib
cp -r /lib64 /container/lib64
cp -r /etc /container/etc
cp -r /opt /container/opt
cp -r /usr /container/usr
cp -r /root /container/root
cp -r /tmp /container/tmp
cp -r /test /container/test

# 设置主机名
hostname Asterinas_container

# 进入 chroot 环境并启动一个交互式 shell，将当前脚本进程替换为 chroot 环境
exec chroot /container /bin/sh

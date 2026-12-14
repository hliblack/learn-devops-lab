# PVE 克隆 VM 身份重复

## 现象
~~~
两台主机 hostname 都是 jenkins、machine-id 相同
~~~
## 判断依据
~~~
1、VM 111 是从 jenkins（110）克隆出来的——克隆会原样继承主机名 jenkins、Dec 7 的 authorized_keys，还有 jenkins 的 SSH 主机密钥和 machine-id
2、还支持“克隆”的旁证：在 .121 上做免密 SSH 直接成功——而那台机器从未上传过你的公钥，除非它继承了 jenkins 的 authorized_keys。
~~~
~~~shellscript
➜ root@DESKTOP-17IHGQ6 ~ ssh -o BatchMode=yes devops@192.168.31.121 "date -Is; hostname; cat /etc/machine-id; stat -c '%y %n' /etc/machine-id /etc/ssh/ssh_host_ed25519_key"
echo "--- jenkins 的 machine-id 对照"
ssh -o BatchMode=yes devops@192.168.31.120 "cat /etc/machine-id"
2026-12-13T23:55:17+08:00
k3s
ae7cd219c12e47418d9c63a9c2ff4421
2026-12-07 22:30:32.104572000 +0800 /etc/machine-id
2026-12-07 22:44:26.488572000 +0800 /etc/ssh/ssh_host_ed25519_key
--- jenkins 的 machine-id 对照
ae7cd219c12e47418d9c63a9c2ff4421
~~~

![image-20261214224906347](https://pic-mk.oss-cn-guangzhou.aliyuncs.com/obsidian/20261214224906374.png)

##根因

克隆继承母机身份未重置

##修复动作

> **克隆/模板化虚拟机后必须重置的四项身份**：
> 
> 
> 
> 1. 主机名 `hostnamectl set-hostname`
> 2. 机器 ID `rm /etc/machine-id && systemd-machine-id-setup`
> 3. SSH host keys（删掉重生成）
> 4. 网络配置（IP、MAC）+ `known_hosts` 里的旧指纹 **为什么**：machine-id 重复会干扰 systemd/journald/DHCP 标识；SSH host key 重复会让两台机器共用同一个“信任锚”，一台被攻破另一台即失效。

~~~shellscript
# 1. 重置 machine-id
sudo rm -f /etc/machine-id /var/lib/dbus/machine-id
sudo systemd-machine-id-setup

# 2. 重新生成 SSH host keys
sudo rm -f /etc/ssh/ssh_host_*
sudo dpkg-reconfigure openssh-server

# 3. 重置 hostname
hostnamectl set-hostname lab-k3s
~~~
## 验证方法
~~~
# 3. 验证
cat /etc/machine-id          # 应该和 jenkins 不一样了
~~~
## 预防
~~~
记住 pve clone vm xuya需要重置四项身份
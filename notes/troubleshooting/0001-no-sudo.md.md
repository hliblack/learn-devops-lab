# Debian 13 netinst ISO 安装后普通用户无法使用sudo

## 现象

~~~
执行 sudo apt install → -bash: sudo: command not found
~~~

## 判断依据

~~~
返回command not found，因为以前很少安装最小化系统，不知道sudo需要安装才能使用
~~~

## 根因

```
最小安装（只选 SSH server + standard utilities）未包含 sudo 包
```

## 修复动作

~~~bash
# 进入root用户安装sudo，并将普通用用户加入sudo，重新登录
su - root
sudo apt install sudo -y
usermod -aG sudo devops
~~~

验证方法

~~~shellscript
# id 输出含 sudo 组；sudo -v 退出码为 0
id 
~~~

预防

~~~
装系统时把 sudo 加进"装完必查清单"
~~~
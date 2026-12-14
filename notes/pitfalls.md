

| 日期 | 现象 | 根因 | 正解 | 一句话教训 |
| --- | --- | --- | --- | --- |
| 12-08 | 最小安装无 sudo | 任务集未包含该软件包 | 用 `su -` 安装 sudo 并加入组 | 安装完成后先检查 sudo |
| 12-08 | 改静态 IP 后出现双 IP | `ifdown` 只清理 ifupdown 自己加的地址，dhclient 的地址成孤儿 | `dhclient -r` + `pkill` + `ip addr del` | 改完后用 `ip a` 复核 |
| 12-08 | 命令无输出，被当作成功 | **把“有没有输出”当判据**，而 `sudo -v` 成功时本就无输出 | 查 `echo $?` 与日志 | 以退出码为准 |
| 12-14 | sshd_config修改失败 | `PasswordAuthentication` 拼写错误 | `PasswordAuthentication` | 粗心不可取 |
| 12-14 | `install /dev/null 文件` 每次运行清空文件 | **`install` 是“复制”语义，而 `/dev/null` 读出来是空的** | 用 `touch`（不存在就建、存在**不动内容**） | 不够了解命令 |
| 12-14 |  `passwd` 从 stdin 喂密码不生效 | **`passwd` 不从标准输入（stdin）读密码**，**它直接打开 `/dev/tty` 读。** | `使用chpasswd` ，它从 stdin 读 `用户名:密码` |  不够了解命令|
| 12-14 | 脚本里 `~` 与会话里的 `~` 不是同一个位置 | 脚本里设置了以root用户运行 |  脚本以 root 运行时 `~` \= `/root`；操作其他`home`目录要写显式路径（`/home/devops/.ssh`）|  注意root权限使用场景|
| 12-14 | `git push` 报 `Repository not found` | 远程仓库没有创建 | 先在github创建仓库 | git不够了解 |
| 12-14 | 克隆的 VM 与母机同主机名、同 machine-id | **克隆后必须重置“机器身份”** |  必须重置的四项身份|  不了解PVE clone机制|
|  |  |  |  |  |
#!/bin/bash
# 行出错就停
set -euo pipefail

# 先判断用户是否为 root，确保脚本以 root 运行
if [ "$(id -u)" -ne 0 ]; then
  echo "请以 root 身份运行" >&2
  exit 1
fi

# 1. 设置时区
echo "设置时区为：Asia/Shanghai"
timedatectl set-timezone Asia/Shanghai

# 查看当前时区
echo "当前时区是：$(timedatectl)"

# 2. 安装软件包，apt 官方说明不保证往后兼容，用 apt-get 更好
echo "安装常用命令：curl vim git sudo"
apt-get update && apt-get install curl vim git sudo -y

# 3. 将普通用户添加到sudo组
echo "判断 devops 用户是否存在"
id -u devops > /dev/null 2>&1 || useradd -m -s /bin/bash devops

# 为devops用户设置密码
echo "为 devops 用户设置密码"
passwd devops <<EOF
123456
123456
EOF

# 已在组里跳过
id -nG devops | grep -qw sudo || usermod -aG sudo devops

# 4. 写入 SSH 公钥到 authorized_keys（权限700/600），公钥存在时不重复追加
echo "写入 SSH 公钥到 authorized_keys"
SSH_DIR="/home/devops/.ssh"
install -d -m 700 -o devops -g devops "$SSH_DIR"
touch "$SSH_DIR/authorized_keys"
chown devops:devops "$SSH_DIR/authorized_keys"
chmod 600 "$SSH_DIR/authorized_keys"

# 公钥已存在就不重复追加
PUBKEY="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExPm8T693Sey3vGz6B0+Ar9wdx0nMH0G9lLXEVyp+y0 hl@pve-lab"
grep -qxF "${PUBKEY}" "$SSH_DIR/authorized_keys" || echo "$PUBKEY" >> "$SSH_DIR/authorized_keys"

# 6. 写 99-hardening.conf 关密码登录
echo "关闭 ssh 密码登录"
CONF_DIR=/etc/ssh/sshd_config.d
CONF_FILE="${CONF_DIR}/99-hardening.conf"

# 6.1 确保目录存在
mkdir -p "$CONF_DIR"

# 6.2 写入加固配置
tee "${CONF_FILE}" > /dev/null << 'EOF'
PasswordAuthentication no
KbdInteractiveAuthentication no
PubkeyAuthentication yes
UsePAM yes
EOF

# 6.3 校验配置，失败则直接退出，不 reload
if sshd -t; then
  echo "[OK] sshd 配置校验通过"
else
  echo "[ERROR] sshd 配置校验失败，已保留原配置，未 reload" >&2
  exit 1
fi

# 6.4 校验通过才 reload，reload vs restart：reload 不会断开现有连接，更安全；restart 会中断所有 SSH 连接，不推荐用在这里。
# Debian 的服务就是 ssh，sshd 是 RHEL/CentOS 的叫法
systemctl reload ssh
echo "[OK] sshd 已 reload, 密码登录已关闭"

# 6.5 确保 sshd 服务已启动
echo "确保 sshd 服务已启动"
systemctl is-active --quiet ssh || { echo "[ERROR] sshd 未运行" >&2; exit 1; }

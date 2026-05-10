#!/bin/bash

# ============================================================
# 创维AI大赛网站 - 阿里云一键部署脚本
# 运行方式：bash deploy.sh
# ============================================================

set -e

echo "=========================================="
echo "  创维AI大赛网站 - 一键部署脚本"
echo "=========================================="
echo ""

# 检测是否为root用户
if [ "$EUID" -ne 0 ]; then
    echo "请使用 root 用户运行此脚本，或执行: sudo bash deploy.sh"
    exit 1
fi

# 1. 更新系统
echo "[1/8] 正在更新系统软件包..."
apt update && apt upgrade -y -qq
echo "✓ 系统更新完成"

# 2. 安装软件
echo ""
echo "[2/8] 正在安装 Nginx, Python3, Supervisor..."
apt install -y nginx python3 python3-pip python3-venv supervisor > /dev/null 2>&1
echo "✓ 软件安装完成"

# 3. 创建目录
echo ""
echo "[3/8] 正在创建目录..."
mkdir -p /var/www/competition/templates
mkdir -p /root/competition-deploy
echo "✓ 目录创建完成"

# 4. 获取本脚本所在目录的文件
echo ""
echo "[4/8] 请将以下文件上传到 /root/competition-deploy/ 目录："
echo "  - app.py"
echo "  - competition.db"
echo "  - templates/index.html"
echo ""
echo "上传方法（在你本地电脑的命令行执行）："
echo "  scp app.py root@172.17.11.121:/root/competition-deploy/"
echo "  scp competition.db root@172.17.11.121:/root/competition-deploy/"
echo "  scp -r templates root@172.17.11.121:/root/competition-deploy/"
echo ""

read -p "确认已上传文件后，按回车继续..."

# 5. 复制文件
echo ""
echo "[5/8] 正在部署网站文件..."
cp /root/competition-deploy/app.py /var/www/competition/
cp /root/competition-deploy/competition.db /var/www/competition/
cp -r /root/competition-deploy/templates /var/www/competition/
echo "✓ 文件部署完成"

# 6. 创建虚拟环境并安装依赖
echo ""
echo "[6/8] 正在配置Python环境..."
cd /var/www/competition
python3 -m venv venv
source venv/bin/activate
pip install flask gunicorn -q
deactivate
echo "✓ Python环境配置完成"

# 7. 配置Supervisor
echo ""
echo "[7/8] 正在配置Supervisor进程管理..."
cat > /etc/supervisor/conf.d/competition.conf << 'EOF'
[program:competition]
directory=/var/www/competition
command=/var/www/competition/venv/bin/gunicorn -w 2 -b 127.0.0.1:5000 app:app
autostart=true
autorestart=true
stderr_logfile=/var/log/competition.err.log
stdout_logfile=/var/log/competition.out.log
user=root
EOF

supervisorctl reread > /dev/null 2>&1
supervisorctl update > /dev/null 2>&1
supervisorctl start competition > /dev/null 2>&1
echo "✓ Supervisor配置完成"

# 8. 配置Nginx
echo ""
echo "[8/8] 正在配置Nginx反向代理..."
cat > /etc/nginx/sites-available/competition << 'EOF'
server {
    listen 80;
    server_name _;

    location / {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

ln -sf /etc/nginx/sites-available/competition /etc/nginx/sites-enabled/competition
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl restart nginx
echo "✓ Nginx配置完成"

# 完成
echo ""
echo "=========================================="
echo "  🎉 部署完成！"
echo "=========================================="
echo ""
echo "请在浏览器中访问你的服务器："
echo "  http://172.17.11.121"
echo ""
echo "常用命令："
echo "  查看网站状态: supervisorctl status competition"
echo "  重启网站服务: supervisorctl restart competition"
echo "  查看网站日志: tail -f /var/log/competition.out.log"
echo "  查看错误日志: tail -f /var/log/competition.err.log"
echo ""

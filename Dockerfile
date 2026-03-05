FROM debian:stable-slim

RUN \
apt update && \
apt upgrade -y && \
apt install curl -y && \
echo "下载sing-box安装包" && \
curl -fsSL -o /tmp/sing-box.deb "https://github.com/SagerNet/sing-box/releases/download/v1.12.5/sing-box_1.12.5_linux_amd64.deb" && \
echo "安装包下载完成" && \
echo "安装sing-box" && \
apt install opensysusers -y && \
apt install /tmp/sing-box.deb -y && \
rm /tmp/sing-box.deb && \
echo "sing-box安装完成" && \
echo "安装环境" && \
apt install jq netcat-traditional cron -y && \
apt clean && \
echo "环境安装完成"

COPY ./main.sh /root/main.sh
COPY ./timeTab /root/timeTab
COPY ./boot.sh /root/boot.sh

CMD ["/usr/bin/bash","/root/boot.sh"]

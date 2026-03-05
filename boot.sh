#!/usr/bin/bash

# boot.sh

PATH=/usr/bin/
SHELL=/usr/bin/bash
cd /root

function init {
	bash ./main.sh > /tmp/status
	if [ $? -eq 0 ]
	then
		echo "初始化成功"
	else
		echo "初始化失败"
		exit 1
	fi
}

function time_task {
	crontab ./timeTab > /dev/null
	bash /etc/init.d/cron start > /dev/null
	if [ $? -eq 0 ]
	then
		echo "创建定时任务成功"
	else
		echo "创建定时任务失败"
		exit 1
	fi
}

function file_server {
	while true
	do
		{
			printf "HTTP/1.1 200 OK\n"
			printf "Connection: keep-alive\n"
			printf "Server: netcat\n"
			printf "Content-Type: application/octet-stream\n"
			printf "Content-Length: %d\n" "$(wc -c < /tmp/china_ip/ip.srs)"
			printf "\n"
			cat "/tmp/china_ip/ip.srs"
		} | nc -C -l -q 1 -p 8181 >> /tmp/client_info

		TIME_DOWNLOAD=`date "+%Y-%m-%d %H:%M:%S"`
		echo "$TIME_DOWNLOAD" >> /tmp/client_info

		if [ $? -eq 0 ]
		then
			echo "下载成功: $TIME_DOWNLOAD" >> /tmp/update.log
			sleep 0.1
		else
			echo "下载失败: $TIME_DOWNLOAD" >> /tmp/update.log
			sleep 0.1 
		fi
	done
}

function run_status {
	tail -s 2.0 -n 20 -f /tmp/update.log
	
	if [ $? -eq 0 ]
	then
		echo "停止打印日志"
	else
		echo "打印日志失败"
	fi
}

init
time_task
bash -c "$(typeset -f file_server); file_server" &
run_status

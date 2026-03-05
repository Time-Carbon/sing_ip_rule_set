#!/usr/bin/bash

# main.sh

export PATH="/usr/bin/"
export SHELL="/usr/bin/bash"

function check_status {
	if [ $? -eq 0 ]
	then
		echo "$1: OK"
		return 0
	else
		echo "$1: FAIL"
		exit 1
	fi
}

# 进入操作文件夹
TARGET_DIR="/tmp/china_ip"
if [ -d "$TARGET_DIR" ]
then
        cd "$TARGET_DIR"
else
        mkdir -p "$TARGET_DIR"
	cd "$TARGET_DIR"
	check_status "创建工作文件夹: $TARGET_DIR"
fi

# 下载china IP数据
curl -fsSL -o ip.txt "https://github.com/misakaio/chnroutes2/raw/refs/heads/master/chnroutes.txt"
check_status "下载IP数据"

# 预处理规则集
sed -i '/^#/d' ip.txt
jq -n --rawfile ips ip.txt '{
        version: 2,
        rules: [
                {
                        ip_cidr: ($ips | split("\n") | map(select(length > 0)))
                }
        ]
}' > ip.json
check_status "预处理IP数据"

# 编译规则集
sing-box rule-set compile ip.json -o ip.srs
check_status "编译规则集"

# 报告完成时间
TIME_END=`date "+%Y-%m-%d %H:%M:%S"`
echo "更新时间：$TIME_END" >> /tmp/update.log

exit 0

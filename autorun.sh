#!/bin/bash

# 彩色输出函数，用于在终端中显示不同颜色的文本
# 来源: https://stackoverflow.com/a/53463162/2886168
cecho(){
    RED="\033[0;31m"      # 红色
    GREEN="\033[0;32m"    # 绿色
    YELLOW="\033[0;33m"   # 黄色
    # ... 可以添加更多颜色
    NC="\033[0m"          # 无颜色（重置）

    printf "${!1}${2} ${NC}\n"
}

# 显示脚本开始运行的提示信息
cecho "GREEN" "Running RDMA Network Load Balancing Simulations (leaf-spine topology)"

# 配置参数
TOPOLOGY="leaf_spine_128_100G_OS2"  # 网络拓扑类型，可选: fat_k8_100G_OS2
NETLOAD="20"                        # 网络负载百分比（20%）
RUNTIME="0.02"                      # 仿真运行时间（0.02秒，用于流量生成）

# 显示当前配置参数
cecho "YELLOW" "\n----------------------------------"
cecho "YELLOW" "TOPOLOGY: ${TOPOLOGY}" 
cecho "YELLOW" "NETWORK LOAD: ${NETLOAD}" 
cecho "YELLOW" "TIME: ${RUNTIME}" 
cecho "YELLOW" "----------------------------------\n"

# 运行无损RDMA实验（使用PFC流控，不使用IRN）
cecho "GREEN" "Run Lossless RDMA experiments..."
# 运行FECMP负载均衡算法实验（后台运行）
python3 run.py --lb fecmp --pfc 1 --irn 0 --simul_time ${RUNTIME} --netload ${NETLOAD} --topo ${TOPOLOGY} 2>&1 > /dev/null & 
sleep 5  # 等待5秒，确保第一个实验有足够时间启动
# 运行LetFlow负载均衡算法实验（后台运行）
python3 run.py --lb letflow --pfc 1 --irn 0 --simul_time ${RUNTIME} --netload ${NETLOAD} --topo ${TOPOLOGY} 2>&1 > /dev/null &
sleep 0.1  # 短暂等待，避免同时启动过多进程
# 运行Conga负载均衡算法实验（后台运行）
python3 run.py --lb conga --pfc 1 --irn 0 --simul_time ${RUNTIME} --netload ${NETLOAD} --topo ${TOPOLOGY} 2>&1 > /dev/null &
sleep 0.1
# 运行ConWeave负载均衡算法实验（后台运行）
python3 run.py --lb conweave --pfc 1 --irn 0 --simul_time ${RUNTIME} --netload ${NETLOAD} --topo ${TOPOLOGY} 2>&1 > /dev/null &
sleep 0.1

# IRN RDMA 实验（当前已注释，如需运行可取消注释）
# 运行IRN RDMA实验（不使用PFC，使用IRN）
# cecho "GREEN" "Run IRN RDMA experiments..."
# python3 run.py --lb fecmp --pfc 0 --irn 1 --simul_time ${RUNTIME} --netload ${NETLOAD} --topo ${TOPOLOGY} 2>&1 > /dev/null &
# sleep 5
# python3 run.py --lb letflow --pfc 0 --irn 1 --simul_time ${RUNTIME} --netload ${NETLOAD} --topo ${TOPOLOGY} 2>&1 > /dev/null &
# sleep 0.1
# python3 run.py --lb conga --pfc 0 --irn 1 --simul_time ${RUNTIME} --netload ${NETLOAD} --topo ${TOPOLOGY} 2>&1 > /dev/null &
# sleep 0.1
# python3 run.py --lb conweave --pfc 0 --irn 1 --simul_time ${RUNTIME} --netload ${NETLOAD} --topo ${TOPOLOGY} 2>&1 > /dev/null &
# sleep 0.1

# 提示所有实验已在后台并行运行
cecho "GREEN" "Runing all in parallel. Check the processors running on background!"

# 单次测试命令示例（已注释）
# python3 run.py --lb conweave --pfc 1 --irn 0 --simul_time 0.02 --netload 10 --topo "leaf_spine_128_100G_OS2"

#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOG_FILE="$SCRIPT_DIR/logs/system.log"

# ==============================
# Collect System Information
# ==============================

CPU=$(top -bn1 | grep "Cpu(s)" | sed -E 's/.* ([0-9.]+) id.*/\1/' | awk '{printf "%.2f", 100 - $1}')

MEMORY=$(free | grep "Mem:" | awk '{printf "%.2f", $3/$2 * 100}')

DISK=$(df / | awk 'NR==2 {print $5}')

TOP_CPU_PROCESS=$(ps aux --sort=-%cpu | head -2 | tail -1)

TOP_MEMORY_PROCESS=$(ps aux --sort=-%mem | head -2 | tail -1)


# ==============================
# System Health Check
# ==============================

if awk "BEGIN {exit !($CPU > 80)}"; then
    CPU_STATUS="WARNING"
else
    CPU_STATUS="HEALTHY"
fi

if awk "BEGIN {exit !($MEMORY > 80)}"; then
    RAM_STATUS="WARNING"
else
    RAM_STATUS="HEALTHY"
fi

DISK_VALUE=${DISK%\%}

if [ "$DISK_VALUE" -gt 80 ]; then
    DISK_STATUS="WARNING"
else
    DISK_STATUS="HEALTHY"
fi


# ==============================
# Overall System Status
# ==============================

if [ "$CPU_STATUS" = "WARNING" ] || \
   [ "$RAM_STATUS" = "WARNING" ] || \
   [ "$DISK_STATUS" = "WARNING" ]; then

    SYSTEM_STATUS="WARNING"

else

    SYSTEM_STATUS="HEALTHY"

fi


# ==============================
# Display Report
# ==============================

echo "Linux System Monitor"
echo "===================="

echo "Date : $(date)"
echo "Uptime : $(uptime -p)"

echo "CPU Usage : $CPU%"
echo "RAM Usage : $MEMORY%"
echo "Disk Usage : $DISK"

echo ""
echo "Top CPU Process :"
echo "$TOP_CPU_PROCESS"

echo ""
echo "Top Memory Process :"
echo "$TOP_MEMORY_PROCESS"

echo ""
echo "CPU Status : $CPU_STATUS"
echo "RAM Status : $RAM_STATUS"
echo "Disk Status : $DISK_STATUS"
echo "System Status : $SYSTEM_STATUS"


# ==============================
# Save Report to Log
# ==============================

echo "Linux System Monitor" >> "$LOG_FILE"
echo "====================" >> "$LOG_FILE"

echo "Date : $(date)" >> "$LOG_FILE"
echo "Uptime : $(uptime -p)" >> "$LOG_FILE"

echo "CPU Usage : $CPU%" >> "$LOG_FILE"
echo "RAM Usage : $MEMORY%" >> "$LOG_FILE"
echo "Disk Usage : $DISK" >> "$LOG_FILE"

echo "Top CPU Process : $TOP_CPU_PROCESS" >> "$LOG_FILE"
echo "Top Memory Process : $TOP_MEMORY_PROCESS" >> "$LOG_FILE"

echo "CPU Status : $CPU_STATUS" >> "$LOG_FILE"
echo "RAM Status : $RAM_STATUS" >> "$LOG_FILE"
echo "Disk Status : $DISK_STATUS" >> "$LOG_FILE"
echo "System Status : $SYSTEM_STATUS" >> "$LOG_FILE"

echo "------------------------------------" >> "$LOG_FILE"

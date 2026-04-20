#!/bin/bash

LOG_FILE="$HOME/bash_pratice/monitor.log"

# Ensure log directory exists
mkdir -p "$(dirname "$LOG_FILE")"

log() {
    echo "$(date) - $1" >> "$LOG_FILE"
}

check_diskusage() {
    THRESHOLD=80
    disk_usage=$(df -h / | awk 'NR>1 {gsub(/%/,""); print $5}')
    if [ "$disk_usage" -gt "$THRESHOLD" ]; then
        log "disk usage $disk_usage% is greater than $THRESHOLD%"
        alert "disk usage $disk_usage% is greater than $THRESHOLD%"
    else
        log "disk usage $disk_usage% is healthy and below the threshold $THRESHOLD%"
    fi
}

check_memory() {
    MEM_THRESHOLD=90
    # Correctly extract memory values (in MB)
    total_memory=$(free | awk '/^Mem:/ {print $2}')
    used_memory=$(free | awk '/^Mem:/ {print $3}')

    # Integer arithmetic: calculate usage percentage
    memory_usage=$(( used_memory * 100 / total_memory ))
    log "Memory used: ${memory_usage}% (${used_memory}MB / ${total_memory}MB)"

    if [ "$memory_usage" -gt "$MEM_THRESHOLD" ]; then
        alert "Memory usage ${memory_usage}% exceeds threshold ${MEM_THRESHOLD}%"
    fi
}

check_cpuusage(){
    idle=$(top -bn1| head -5 | awk '/^%Cpu(s):/ {gsub(/,/,"");print 100 - $5}')
    log "Cpu usage is $idle"
}

alert() {
    WEBHOOK_URL="YOUR_ACTUAL_WEBHOOK_URL_HERE"  # Replace with real URL
    if [[ -z "$WEBHOOK_URL" || "$WEBHOOK_URL" == "YOUR_ACTUAL_WEBHOOK_URL_HERE" ]]; then
        log "Alert: $1 (webhook not configured)"
        return 0
    fi
    curl -s -X POST -H 'Content-type: application/json' \
         --data "{\"text\": \"$1\"}" \
         "$WEBHOOK_URL"
}

check_diskusage
check_memory

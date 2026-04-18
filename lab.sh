#!/bin/bash
# DevOps Performance Diagnostics

echo "==========================="
echo "DevOps Diagnostics Pratice Lab"
echo ""

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Lab 1: Disk Usage Analysis
lab1_disk_usage(){
    echo -e "${GREEN}=== LAB 1: Disk Usage Analysis === ${NC}"
    echo ""

    echo "1. Check overall disk space:"
    echo "Command df -h"
    df -h
    echo ""
    read -p "Press Enter to continue..."

    echo ""
    echo "2. Check inode usage (file count limits):"
    echo "Command df -i"
    df -i
    echo ""
    read -p "Press Enter to continue..."

    echo ""
    echo "3. Analyze current directory sizes:"
    echo "Command: du -sh * 2>/dev/null | sort -hr | head -10"
    du -sh * 2>/dev/null | sort -hr | head -10
    echo ""

    echo -e "${YELLOW}Exercise:${NC}Navigate to /var and run 'sudo dh -sh * | sort -hr' to find largest dirs"
    echo ""
}

# Lab 2: Memory Analysis
lab2_memory(){
    echo -e "${GREEN}=== LAB 2: MEMORY Analysis ===${NC}"
    echo ""

    echo "1. Current memory status:"
    echo "Command: free -h"
    free -h
    echo ""
    read -p "Press Enter to continue..."

    echo ""
    echo "2. Detailed memory stats (5 snapshots):"
    echo "Command: vmstat 1 5"
    vmstat 1 5
    echo "Watch the 'free' and 'si/so' colums"
    read -p "Press Enter to continue..."

    echo ""
    echo "3. top 10 memory-consuming processes"
    echo "Command: ps aux --sort=-%mem | head -11"
    ps aux --sort=-%mem | head -11
    echo ""

    echo -e "${GREEN}Exercise:${NC} Run 'top -o %MEM' and press 'q' to exit"
    echo "Look for processes using >10% memory"
    echo ""
}

# Lab 3: I/O Performance (require systat)
lab3_io(){
    echo -e "${GREEN}=== LAB 3: I/O Performance ===${NC}"
    echo ""

    if ! command -v iostat &> /dev/null; then
        echo -e "${RED}iostat not found!&\${NC}"
        echo "Then run this lab again"
        echo ""
        return
    fi

    echo "1. Basic I/O statistics"
    echo "Command: iostat"
    iostat
    echo ""
    read -p "Press Enter to continue..."

    echo ""
    echo "2. Extended I/O stats (3 updates, 2 sec apart):"
    echo "Command: iostat -x 2 3"
    iostat -x 2 3
    echo ""
    echo "Look for '%util' column - high values (>80%) indicate bottleneck"
    read -p "Press Enter to continue..."

    echo ""
    if command -v iotop &> /dev/null; then
        echo "3. Real-time I/O monitor available"
        echo "Run: sudo iotop -o (Shows only active processes)"
    else
        echo "3. Install iotop for real-time I/O monitoring:"
        echo "sudo pacman -S iotop"
    fi
    echo ""
}

# Lab 4: Log Analysis
lab4_logs(){
    echo -e "${GREEN}=== LAB 4: Log Analysis ===${NC}"
    echo ""

    echo "1. Recent system log entries:"
    echo "Command tail -20 /var/log/syslog (or /var/log/messages)"
    if [ -f /var/log/syslog ]; then
        tail -20 /var/log/syslog
    elif [ -f /var/log/messages ]; then
        tail -20 /var/log/messages
    else
        echo "Standard log file not found - using journalctl instead:"
        journalctl -n -20
    fi
    echo ""
    read -p "Press Enter to continue..."

    echo ""
    echo "2. Authentication logs (last 10 entries):"
    echo "Command: tail -10 /var/log/auth.log (or /var/log/secure)"
    if [ -f /var/log/auth.log ]; then
        tail -10 /var/log/auth.log 2>/dev/null || echo "Permission denied - try sudo tail -10 /var/log/auth.log"
    elif [ -f /var/log/secure ]; then
        tail -10 /var/log/secure.log 2>/dev/null || echo "Permission denined - try sudo tail -10 /var/log/secure"
    else
        echo "Auth log not found - using journalctl"
        journalctl -u ssh -n 10 2>/dev/null || echo "Try : sudo journalctl -u ssh -n 10"
    fi
    echo ""
    read -p "Press Enter to continue"

    echo ""
    echo "3. Log directory structure"
    echo "Command: ls -lh /var/log"
    ls -lh  /var/log | head -20
    echo ""

    echo -e "${YELLOW}Exercise:${NC} Search for errors in system log"
    echo "Command: sudo grep -i error /var/log/syslog | tail 20"
    echo ""
}

lab5_troubleshooting(){
    echo -e "${GREEN}=== LAB 5: Troubleshooting Scenario ===${NC}"
    cho ""

    echo -e "${YELLOW}Scenario: Your server is running slow${NC}"
    echo "Let's investigate systematically..."
    echo ""

    echo "Step 1: Check disk space"
    echo "-----"
    df -h | grep -E '(Filesystem|/$|/home)'
    echo ""

    echo "Step 2: Check memory"
    echo "-----"
    free -h
    echo ""

    echo -e "${YELLOW}Analysis Questions:${NC}"
    echo "1. Is any disk >80% full?"
    echo "2. Is swap being used heavily ?"
    echo "3. Are any processes using >50% CPU"
    echo "4. Is the load average higher than CPU count"
    echo ""
}

# Lab 6: Create Monitoring Script
lab6_monitoring_script(){
    echo -e "{GREEN}=== LAB 6: Create Basic Monitoring Script ===${NC}"
    echo ""

    echo "Creating a simple monitoring script.."

    cat > /tmp/basic_monitor.sh << 'EOF'
#!bin/bash
# Basic System Monitor
echo "System Heath Check - ${date}"
echo "============================"
echo ""

# Disk Usage
echo "Disk Usage:"
df -h / /home 2>/dev/null | grep -v tmpfs
echo ""

# Memory
echo "Memory:"
free -h | grep -E '(MEM|Swap)'
echo ""

# Top 5 CPU processes
echo "Top 5 CPU Processes"
ps aux --sort=-%cpu | head -6
echo ""

# Top 5 Memory processes
echo "Top 5 Memory Processes"
ps aux --sort=-%mem | head -6
echo ""

# Load average
echo "System Load:"
uptime
echo ""

# Check for high disk usage
DISK_USAGE=$(df -h / | tail -1 | awk '{print $5}'| sed 's/%//')
if [ "$DISK_USAGE" -gt 80]; then
    echo "WARNING: Root disk usage is ${DISK_USAGE}%!"
fi
EOF
    chmod +x /tmp/basic_monitor.sh
    echo "Script created at : /tmp/basic_monitor.sh"
    echo ""
    echo "Running it now"
    echo "--------"
    /tmp/basic_monitor.sh
    echo ""

    echo -e "${YELLOW}Exercise:${NC} Modify the script to:"
    echo "1. Add memory usage alerts (>90%)"
    echo "2. Check for high swap usage"
    echo "3. Save output to a log file"
    echo ""
}

main_menu(){
    while true; do
        echo ""
        echo "======================"
        echo "DevOps Diagnostics Pratice Labs"
        echo "======================"
        echo "1. Lab 1: Disk Usage Analysis"
        echo "2. Lab 2: Memory Analysis"
        echo "3. Lab 3: I/O Performance"
        echo "4. Lab 4: Log Analysis"
        echo "5. Lab 5: Troubleshooting Scenario"
        echo "6. Lab 6: Create Monitoring Script"
        echo "7. Run All Labs"
        echo "0. Exit"
        echo ""
        read -p "Select a lab (0-7):" choice

        case $choice in
            1) lab1_disk_usage ;;
            2) lab2_memory ;;
            3) lab3_io ;;
            4) lab4_logs ;;
            5) lab5_troubleshooting ;;
            6) lab6_monitoring_script ;;
            7)
                lab1_disk_usage
                lab2_memory
                lab3_io
                lab4_logs
                lab5_troubleshooting
                lab6_monitoring_script
                ;;
            0)
                echo "Exiting. Happy Learning!"
                exit 0
                ;;
            *)
                echo -e "${RED}Invalid choice${NC}"
                ;;
        esac
    done
}
if [ "$1" == "all" ]; then
    lab1_disk_usage
    lab2_memory
    lab3_io
    lab4_logs
    lab5_troubleshooting
    lab6_monitoring_script
else
    main_menu
fi

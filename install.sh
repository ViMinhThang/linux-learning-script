#!/bin/bash
LOG_FILE="$HOME/bash_pratice/install.log"
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
set -eu
trap 'cleanup' SIGINT SIGTERM EXIT
VERBOSE=false
packages=()
log(){
    if [ $VERBOSE = true ];then
        echo "$(date) - $1"
    fi
    echo "$(date) - $1" >> $LOG_FILE
}

check_network(){
    if ping -c 1 google.com > /dev/null; then
        log "Network connected"
    else
         log "There is an error while trying to connect to network"
    fi
}

install_packages(){
    for package in "$@"; do
        log "checking if the package $package is installed"
        if  sudo pacman -Q $package 2> /dev/null ; then
            log "package $package is already installed"
        else
            log "package $package is not installed in the system, installing...."
            sudo pacman -S --noconfirm $package
            status=$?
            if [ $status -eq 0 ]; then
                log "Done installing package $package"
            else
                log "There is an error installing package $package"
            fi
        fi
    done
}

manage_service(){
    log "Restarting systemd daemon"
    if systemctl daemon-reload 2>/dev/null;then
        log "Restarting systemd daemon successfully"
    else
        log "There is an error while restarting the daemon"
    fi
    for package in "$@"; do
        log "checking if package $package have a service file"
        if systemctl cat $package.service &>/dev/null;then
            log "Starting service for package $package"
            if sudo systemctl enable $package 2> /dev/null;then
                if sudo systemctl start $package 2> /dev/null;then
                    log "Start service for package $package successfully"
                else
                    log "There is an error while starting service for package $package"
                fi
            else
                log "Cannot enable service for package $package"
            fi
        else
            log "package $package not a service skipping...."
        fi
    done
}



cleanup(){
    log "Script got Interrupt with SIGINT"
}

while getopts "vh" opt; do
    case $opt in
        v) VERBOSE=true ;;
        h) echo "Usage: ./install.sh [-v] [-h] package1 package2" ;;
    esac
done

shift $((OPTIND -1))


if [ -f packages.conf ];then
    while read package;do
        packages+=("$package")
    done < packages.conf
else
    log "packages.conf not found"
    exit 1
fi



check_network
install_packages ${packages[@]}
manage_service ${packages[@]}

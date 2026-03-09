#!/bin/bash
# This is a utility that checks whether the host is connected to internet through any interface.

PURPLE="\033[38;5;126m"
DULL="\033[38;5;8m"
GREEN="\033[38;5;2m"
WHITE="\033[38;5;15m"
RESET="\033[0m"

opt_n() {
  printf "%-30b %-30b %-30b\n" "${GREEN}$1" "$2" "$3${RESET}"
}


head__display() {
  printf "%-30b %-30b %-30b %-30b\n" "${WHITE}DEVICE" "CONNECTION" "INTERNET" "IP ADDRESS${RESET}"
}


nhead__display() {
  printf "%-30b %-30b %-30b %-30b\n" "${WHITE}DEVICE" "CONNECTION" "INTERNET${RESET}"
}

down__display() {
  printf "%-32b %-30b %-30b\n" "${PURPLE}$1" "$2" "$3" "$4${RESET}"
}


init__display() {
  printf "%-30b %-30b %-29b %-30b\n" "${GREEN}$1" "$2" "$3" "$4${RESET}"
}


disconnect__display() {
  printf "%-30b %-30b %-30b\n" "${DULL}$1" "$2" "$3${RESET}"
}


version_info() {
  echo "ncheck v1.0"
  echo "ncheck a Network interfacec Checker is a networking utility for linux."
  echo "This tool is created by developer Dev Soni."
}


help_opt() {
  echo "Usage: ncheck [OPTIONS]"
  echo "Available Arguments:"
  printf "%-15s %-15s\n" "-h :" "Displays help and lists available flags"
  printf "%-15s %-15s\n" "-n :" "To display output without IP addresses"
  printf "%-15s %-15s\n" "-v :" "Displays version info"
}

bash /usr/local/share/ncheck/config_iface.sh
while getopts 'hnv' OPTION; do
  case ${OPTION} in
    h) help_opt; exit 0;;
    n) ip_status=false;;
    v) version_info; exit 0;;
    *) help_opt; exit 1
      ;;
  esac
done


if ${ip_status}; then head__display; else nhead__display; fi
for interface in /etc/interface/*.inf
do
  interface=$(cat ${interface} | tr -d ' ')
  if [ ! -d "/sys/class/net/${interface}" ]; then
    disconnect__display "${interface}" "down" "down"
    continue
  fi
  IP=$(ifconfig ${interface} 2> /dev/null | awk -F'inet ' '{print$2}' | awk '{print $1}' | xargs)
  if cat /sys/class/net/${interface}/carrier > /dev/null 2>&1; then
    STATUS=$(cat /sys/class/net/${interface}/carrier)
  else
    disconnect_display "${interface}" "down" "down"
    continue
  fi

  if [[ "${STATUS}" != 0 ]]; then
    if ping -c 2 -W 1 8.8.8.8 > /dev/null 2>&1
    then
      if ${ip_status}; then
        init__display "${interface}" "up" "up" "${IP}"

      elif ! ${ip_status}; then
        opt_n "${interface}" "up" "up"
      fi

    else
      down__display "${interface}" "up" "down"
    fi

  else
    disconnect__display "${interface}" "down" "down"
  fi
done

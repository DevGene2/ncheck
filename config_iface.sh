#!/bin/bash
# It reads interfaces from '/proc/net/dev' file and outputs them to their respected files behalf of their starting letters which represents their interfaces.

usb="/etc/interface/usbt.inf"
wlan="/etc/interface/nic.inf"
eth="/etc/interface/eth.inf"

cat '/proc/net/dev' | awk '{print $1}' | sed 1,2d | tr -d ':' | while read -r ID
do
  if [[ "${ID}" != "lo" ]]; then
    case ${ID} in
      "enx"*) echo "${ID}" > ${usb}
        ;;
      "wl"*) echo "${ID}" > ${wlan}
        ;;
      "enp"*) echo "${ID}" > ${eth}
        ;;
      *) bash /usr/local/share/ncheck/locat_iface.sh
    esac
  fi
done


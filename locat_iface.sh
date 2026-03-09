#!/usr/bin/env bash
# Locate interfaces if not registered in /etc/interface.
# Checks if interface entry is whether present in rinterface, if no then checks further present in 'uinterface' file.
# Creates interface file in /etc/interface and add interface entry in 'uinterface' file


unregistered="/etc/interface/config/uinterface"
registered="/etc/interface/config/rinterface"
SERIAL=$(wc -l /etc/interface/config/uinterface | awk '{print $1}')

bash /usr/local/share/ncheck/insert_iface.sh
cat '/proc/net/dev' | sed 1,2d | awk '{print $1}' | tr -d ':' | while read -r iface
do
  if [[ "${iface}" != "lo" ]]; then
    if [[ "${iface}" != "enx"* ]] && [[ "${iface}" != "wl"* ]] && [[ "${iface}" != "enp"* ]]; then
      if ! grep -q "${iface}" "${registered}"; then
        if ! grep -q "${iface}" "${unregistered}"; then
          echo "${iface}" >> "/etc/interface/urdev${SERIAL}.inf"
          echo "${iface}" >> "${unregistered}"
        fi
      fi
    else
      bash /usr/local/share/ncheck/config_iface.sh
    fi
  fi
done

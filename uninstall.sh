#!/bin/bash
# This scripts removes ncheck and other auxiliary files from the device.


if [[ ${EUID} != 0 ]]; then echo -e "\033[38;5;1mERROR\033[0m:This script requires super user privileges!"; exit 1; fi
ERROR_COUNT=0
ERROR__CHECK() {
  if [ $1 -ne 1 ] || [ $1 -ne 0 ]; then ERROR_COUNT=$((ERROR_COUNT + 1)); fi
}
echo "Removing Interface files..."
sudo rm -r "etc/interface" &> /dev/null; ERROR__CHECK $?
sudo rm -r "/usr/local/bin/ncheck" &> /dev/null; ERROR__CHECK $?
sleep 0.3s
echo "Cleaning up directories..."
sudo rm -r "/usr/local/share/ncheck" &> /dev/null; ERROR__CHECK $?
if [ ${ERROR_COUNT} -eq 0 ]; then
  sleep 0.5s
  echo "ncheck has been removed from this device successfully"
else
  echo -e "\033[38;5;1mERROR\033[0m: failed to remove ncheck, may encountered errors while uninstallation"
  exit 1
fi

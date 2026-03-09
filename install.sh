#!/bin/bash
# This is a safe installation setup for ncheck.


DIR="$(cd "$(dirname ${BASH_SOURCE[0]})" && \
  pwd)"
path="/usr/local/share/ncheck"
config_dir="/etc/interface/config"

if [[ ${UID} != 0 ]]; then
  echo -e "\033[38;5;1mERROR\033[0m: This script requires super user privileges!"
  exit 1
fi

onexit() {
  echo -e "\033[38;5;1mERROR\033[0m: installation interrpted!"
  sleep 0.3s
  echo "Cleaning up corrupted files..."
  for file in ${path}/*.sh
  do
    sudo rm -r ${file}
  done
  sudo rm -r /usr/local/share/ncheck
  sudo rm -r /etc/interface
  sudo rm -r /usr/local/bin/ncheck
  exit 1
}
trap onexit INT

ERROR_COUNT=0
ERROR__CHECK() {
  if [[ $1 != 0 ]]; then
    ERROR_COUNT=$((ERROR_COUNT + 1))
  fi
}


STATUS=0
if [[ ! -d "/etc/interface" ]]; then
  sudo mkdir -p /etc/interface; ERROR__CHECK $?
  chmod 777 "/etc/interface"; ERROR__CHECK $?
else
  STATUS=$((STATUS + 1))
fi

if [[ ! -d ${config_dir} ]]; then
  mkdir -p ${config_dir}; ERROR__CHECK $?
else
  STATUS=$((STATUS + 1))
fi

if [[ ! -d ${path} ]]; then
  sudo mkdir -p ${path}; ERROR__CHECK $?
else
  STATUS=$((STATUS + 1))
fi


NO_FILE() {
  echo -e "\033[38;5;1mERROR\033[0m: ${1} file is missing"
  exit 1
}


tool_files=( 'ncheck.sh' 'config_iface.sh' 'insert_iface.sh' 'locat_iface.sh' 'rinterface' 'uinterface' )
for COUNT in ${!tool_files[@]}
do
  [[ ! -f "${DIR}/${tool_files[${COUNT}]}" ]] && NO_FILE ${tool_files[${COUNT}]}
done

if [[ ! -f "/usr/local/bin/ncheck" ]]; then
  sudo cp "${DIR}/ncheck.sh" /usr/local/bin/ncheck; ERROR__CHECK $?
  sudo chmod 755 /usr/local/bin/ncheck; ERROR__CHECK $?
else
  STATUS=$((STATUS + 1))
fi


for FILE in ${DIR}/*.sh
do
  case $(basename ${FILE}) in
    "config_iface.sh"|"insert_iface.sh"|"locat_iface.sh")
      if [[ ! -f ${path}/${FILE} ]]; then
        sudo cp "${FILE}" ${path}/$(basename ${FILE}); ERROR__CHECK $?
        sudo chmod 755 ${path}/$(basename ${FILE}); ERROR__CHECK $?
        STATUS=$((STATUS + 1))
      fi
      ;;
  esac
done

for iFILE in ${DIR}/*interface
do
  case $(basename ${iFILE}) in
    "rinterface"|"uinterface")
      if [[ ! -f ${config_dir}/${iFILE} ]]; then
        sudo cp "${iFILE}" ${config_dir}/$(basename ${iFILE}); ERROR__CHECK $?
        sudo chmod 755 ${config_dir}/$(basename ${iFILE}); ERROR__CHECK $?
        STATUS=$((STATUS + 1))
      fi
      ;;
  esac
done

# Terminating Status
case ${ERROR_COUNT} in
  0) case ${STATUS} in
    9) echo "ncheck is already installed";;
    0) echo "ncheck installed successfully";;
    *) echo "ncheck installed successfully but some files or/and directory were already there";;
  esac;;
  *) case ${STATUS} in
    0) echo -e "\033[38;5;11mWARNING\033[0m: ncheck installed but some files may be corrupted";;
    9) echo -e "\033[38;5;11mWARNING\033[0m: ncheck is already installed but some files are corrupted";;
  esac
  ;;
esac

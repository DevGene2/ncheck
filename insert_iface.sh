#!/bin/bash
# This script only job is to enter registered interfaces which are not present in 'rinterface' file yet.

DIR="/etc/interface"
Rfile="${DIR}/config/rinterface"
for interface in ${DIR}/*.inf
do
  if [[ $(basename "${interface}") != ur*.inf ]]; then
    if ! grep -q $(cat ${interface}) ${Rfile}; then
      cat ${interface} >> ${Rfile}
    fi
  fi
done

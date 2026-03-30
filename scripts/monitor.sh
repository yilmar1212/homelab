#!/bin/bash

SERVICIOS=("nginx" "ssh")
LOG="$HOME/monitor-homelab.log"

echo "[$(date)] Iniciando monitoreo..." >> $LOG

for SERVICIO in "${SERVICIOS[@]}"; do
    if ! systemctl is-active --quiet $SERVICIO; then
        echo "[$(date)] ⚠️  $SERVICIO caído. Reiniciando..." >> $LOG
        systemctl restart $SERVICIO
        echo "[$(date)] ✅ $SERVICIO reiniciado." >> $LOG
    else
        echo "[$(date)] ✅ $SERVICIO OK" >> $LOG
    fi
done

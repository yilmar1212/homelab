#!/bin/bash

LOG="$HOME/reportes.log"

echo "========================================" >> $LOG
echo "  REPORTE DIARIO - $(date)" >> $LOG
echo "========================================" >> $LOG
echo "" >> $LOG
echo "UPTIME: $(uptime -p)" >> $LOG
echo "" >> $LOG
echo "RAM:" >> $LOG
free -h | grep Mem >> $LOG
echo "" >> $LOG
echo "DISCO:" >> $LOG
df -h / | tail -1 >> $LOG
echo "" >> $LOG
echo "SERVICIOS:" >> $LOG
for S in nginx ssh cron; do
    STATUS=$(systemctl is-active $S)
    echo "  $S: $STATUS" >> $LOG
done
echo "" >> $LOG
echo "ULTIMOS ERRORES:" >> $LOG
journalctl -p err --since "24 hours ago" --no-pager | tail -5 >> $LOG
echo "" >> $LOG

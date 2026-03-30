#!/bin/bash

echo "================================"
echo "   HOMELAB SERVER STATUS"
echo "================================"
echo ""
echo "📅 Fecha: $(date)"
echo "⏱  Uptime: $(uptime -p)"
echo ""
echo "💾 RAM:"
free -h | grep Mem
echo ""
echo "💿 Disco:"
df -h / | tail -1
echo ""
echo "⚙️  Servicios:"
systemctl is-active nginx && echo "  nginx:  ✅ activo" || echo "  nginx:  ❌ caído"
systemctl is-active ssh && echo "  ssh:    ✅ activo" || echo "  ssh:    ❌ caído"
echo ""
echo "================================"

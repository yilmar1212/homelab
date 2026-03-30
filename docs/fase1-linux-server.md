# Fase 1 — Linux Server Base

## Instalación
- KVM + QEMU + Virt-Manager instalado en Arch Linux
- Ubuntu Server 24.04 LTS como VM (4GB RAM, 2 CPU, 40GB disco)
- OpenSSH instalado y configurado

## Acceso
```bash
ssh yilmar@192.168.122.136
```

## Servicios instalados
- **Nginx** — servidor web en puerto 80
- **OpenSSH** — acceso remoto

## Scripts
| Script | Función | Frecuencia |
|--------|---------|------------|
| status.sh | Reporte rápido del servidor | Manual |
| monitor.sh | Monitoreo y autoreparación | Cada 5 min (cron) |
| reporte.sh | Reporte diario en log | 8am diario (cron) |

## Comandos útiles aprendidos
- `systemctl start/stop/restart/enable/disable servicio`
- `journalctl -u servicio -f`
- `htop` — monitor de recursos
- `chmod`, `chown` — permisos
- `crontab -e` — tareas programadas

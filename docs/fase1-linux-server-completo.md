# Fase 1 — Linux Server Base

## Objetivo

Montar un servidor Linux virtualizado dentro de la laptop, administrable remotamente por SSH, con servidor web funcional y automatización básica. Todo esto simula un entorno de servidor real como los que se usan en empresas.

---

## 1. Instalación de KVM/QEMU en Arch Linux

### ¿Qué es KVM/QEMU?

**KVM (Kernel-based Virtual Machine)** es el hipervisor nativo de Linux. Aprovecha las instrucciones de virtualización del procesador (Intel VT-x / AMD-V) para crear máquinas virtuales con rendimiento casi nativo.

**QEMU** es el emulador que trabaja junto a KVM para gestionar el hardware virtual de cada VM (disco, red, CPU, RAM).

**Virt-Manager** es la interfaz gráfica para gestionar VMs con KVM/QEMU.

### Verificación de soporte KVM

```bash
lsmod | grep kvm
```

**Resultado esperado:**
```
kvm_intel    524288  0
kvm          1564672  1 kvm_intel
irqbypass    16384   1 kvm
```

- `kvm_intel` → módulo para procesadores Intel (VT-x activado)
- `kvm` → módulo principal del hipervisor

### Instalación de paquetes

```bash
sudo pacman -S qemu-desktop virt-manager libvirt dnsmasq
```

| Paquete | Función |
|---|---|
| `qemu-desktop` | Motor de virtualización para arquitecturas x86 de escritorio |
| `virt-manager` | Interfaz gráfica para gestionar VMs |
| `libvirt` | API y daemon que conecta Virt-Manager con QEMU/KVM |
| `dnsmasq` | Servidor DHCP/DNS para la red virtual de las VMs |

**¿Por qué qemu-desktop y no qemu-full?** `qemu-full` incluye soporte para todas las arquitecturas (ARM, MIPS, RISC-V, etc.) pesando mucho más. Para un homelab de Linux + Redes solo necesitamos x86_64, que cubre `qemu-desktop`.

### Paquetes adicionales requeridos

```bash
sudo pacman -S bridge-utils
sudo pacman -S dmidecode
sudo pacman -S iptables-nft
```

- `bridge-utils`: herramientas para crear interfaces de red puente (virbr0)
- `dmidecode`: lee información del hardware del sistema
- `iptables-nft`: backend moderno de firewall, reemplaza iptables clásico

**Nota:** Al instalar `iptables-nft` se desinstala `iptables` clásico automáticamente ya que son conflictivos.

### Activación del servicio libvirt

```bash
sudo systemctl enable --now libvirtd
```

- `enable` → activa el servicio para que arranque automáticamente con el sistema
- `--now` → lo inicia inmediatamente sin necesidad de reiniciar

### Agregar usuario al grupo libvirt

```bash
sudo usermod -aG libvirt $(whoami)
newgrp libvirt
```

- `usermod -aG libvirt` → agrega el usuario al grupo libvirt
- Sin esto, Virt-Manager requeriría `sudo` para cada operación
- `newgrp` → aplica el cambio de grupo en la sesión actual sin reiniciar

### Activar la red virtual por defecto

```bash
sudo virsh net-start default
sudo virsh net-autostart default
```

- `net-start default` → inicia la red NAT virtual (`192.168.122.0/24`)
- `net-autostart` → la activa automáticamente al arrancar el sistema
- Esta red es la que permite que las VMs tengan internet

**Problema encontrado:** Al intentar iniciar la red apareció el error `No es capaz de crear puente virbr0`. Se resolvió instalando los paquetes faltantes y reiniciando el sistema para que los módulos del kernel nuevos coincidieran con el kernel en ejecución.

---

## 2. Instalación de Ubuntu Server 24.04 LTS

### ¿Por qué Ubuntu Server?

Ubuntu Server 24.04 LTS (Long Term Support) es:
- El sistema operativo de servidor más usado en la industria
- Tiene soporte garantizado hasta 2029
- Base para aprender administración de sistemas Linux
- Compatible con todas las herramientas y servicios del homelab

### Configuración de la VM

| Parámetro | Valor | Motivo |
|---|---|---|
| RAM | 4096 MB (4 GB) | Suficiente para un servidor con servicios múltiples |
| CPUs | 2 | Balance entre rendimiento y recursos del host |
| Disco | 40 GB | Espacio suficiente para servicios, logs y práctica |
| Red | Red virtual default (NAT) | Acceso a internet y comunicación con el host |
| SO | Ubuntu Server 24.04 LTS | Versión estable con soporte largo |

### Proceso de instalación

1. **Tipo de instalación:** Ubuntu Server (completo, no minimizado)
2. **Red:** DHCP automático → IP asignada: `192.168.122.136`
3. **Proxy:** ninguno
4. **Mirror:** `http://archive.ubuntu.com/ubuntu/` (oficial)
5. **Disco:** LVM sobre disco completo de 40GB
   - **LVM (Logical Volume Manager):** permite redimensionar particiones sin reiniciar, estándar en servidores
   - Partición `/boot`: 2GB
   - Volumen lógico `/`: ~19GB en grupo LVM
6. **Usuario:** yilmar / contraseña personal
7. **SSH:** OpenSSH instalado y habilitado con autenticación por contraseña

**¿Por qué LVM?** LVM es el estándar en servidores Linux porque permite expandir, reducir y gestionar el almacenamiento de forma flexible sin necesidad de reiniciar o reparticionar el disco físico.

---

## 3. Configuración de acceso SSH

### ¿Qué es SSH?

SSH (Secure Shell) es el protocolo estándar para administrar servidores remotamente de forma segura. Cifra toda la comunicación entre el cliente y el servidor.

### Conexión al servidor

```bash
# Desde Arch Linux
export TERM=xterm-256color
ssh yilmar@192.168.122.136
```

**¿Por qué export TERM?** Kitty (el emulador de terminal de Arch) usa `xterm-kitty` como tipo de terminal. Muchos servidores no reconocen este tipo y dan error al abrir editores como nano. Exportar `xterm-256color` es compatible con prácticamente todos los sistemas.

Para que no sea necesario exportarlo cada vez, se agregó al `.bashrc`:

```bash
echo 'export TERM=xterm-256color' >> ~/.bashrc
source ~/.bashrc
```

### Primera actualización del sistema

```bash
sudo apt update && sudo apt upgrade -y
```

- `apt update` → actualiza la lista de paquetes disponibles
- `apt upgrade -y` → instala todas las actualizaciones sin pedir confirmación
- Siempre debe hacerse después de instalar un servidor nuevo

---

## 4. Exploración del sistema de archivos Linux

### Comandos básicos de navegación

```bash
whoami          # Muestra el usuario actual
hostname        # Muestra el nombre del servidor
pwd             # Muestra el directorio actual (Print Working Directory)
uptime          # Tiempo que lleva encendido el sistema y carga promedio
free -h         # Uso de RAM en formato legible (human-readable)
df -h           # Uso de disco por partición (disk free)
ls              # Lista archivos del directorio actual
ls -la          # Lista con permisos, propietario, tamaño y archivos ocultos
cd /ruta        # Cambiar de directorio
cat archivo     # Mostrar contenido de un archivo
```

### Archivos de configuración importantes explorados

| Archivo | Contenido |
|---|---|
| `/etc/os-release` | Versión del sistema operativo |
| `/etc/hostname` | Nombre del servidor |
| `/etc/hosts` | Resolución de nombres local (antes de DNS) |
| `/etc/passwd` | Lista de usuarios del sistema |
| `/etc/` (directorio) | Todos los archivos de configuración del sistema |

### Estructura del archivo /etc/passwd

```
yilmar:x:1000:1000:Yilmar:/home/yilmar:/bin/bash
  │    │   │     │    │        │           │
nombre │  UID   GID  info    home        shell
     contraseña
     (en /etc/shadow)
```

---

## 5. Gestión de usuarios y permisos

### Gestión de usuarios

```bash
# Ver usuarios con shell de login
cat /etc/passwd | grep -v nologin

# Ver grupos del usuario actual
groups

# Crear un nuevo usuario
sudo adduser estudiante

# Ver los últimos usuarios en /etc/passwd
cat /etc/passwd | tail -5
```

### Sistema de permisos Linux

Los permisos en Linux se dividen en tres bloques:

```
-rw-rw-r--
│ │  │  └── Otros (others): solo lectura
│ │  └───── Grupo (group): lectura y escritura
│ └──────── Dueño (owner): lectura y escritura
└────────── Tipo: - archivo, d directorio, l enlace
```

Cada permiso tiene un valor numérico:
- `r` (read) = 4
- `w` (write) = 2
- `x` (execute) = 1

Se suman para obtener el número de cada bloque:
- `7` = rwx (4+2+1) → acceso total
- `6` = rw- (4+2) → lectura y escritura
- `5` = r-x (4+1) → lectura y ejecución
- `4` = r-- (4) → solo lectura
- `0` = --- → sin permisos

### Comandos de permisos practicados

```bash
# Crear archivo de prueba
touch archivo.txt
echo "Hola homelab" > archivo.txt

# Ver permisos actuales
ls -la archivo.txt

# Cambiar permisos
chmod 660 archivo.txt    # dueño y grupo: leer/escribir; otros: nada
chmod 600 archivo.txt    # solo dueño puede leer/escribir
chmod 755 archivo.txt    # dueño: todo; grupo y otros: leer/ejecutar

# Cambiar propietario
sudo chown estudiante:estudiante archivo.txt
```

**Regla importante:** Para borrar un archivo en Linux, lo que importa es el permiso de escritura del **directorio que lo contiene**, no del archivo en sí.

---

## 6. Gestión de servicios con systemctl

### ¿Qué es systemd/systemctl?

`systemd` es el sistema de inicio de los sistemas Linux modernos. Gestiona todos los servicios (procesos en segundo plano) del sistema. `systemctl` es la herramienta de línea de comandos para interactuar con systemd.

### Comandos systemctl esenciales

```bash
systemctl status nginx          # Ver estado detallado del servicio
systemctl start nginx           # Iniciar el servicio
systemctl stop nginx            # Detener el servicio
systemctl restart nginx         # Reiniciar (stop + start)
systemctl reload nginx          # Recargar configuración sin reiniciar
systemctl enable nginx          # Activar arranque automático al inicio
systemctl disable nginx         # Desactivar arranque automático
systemctl list-units --type=service --state=running  # Ver todos los servicios activos
```

### Estados de los servicios

| Estado | Significado |
|---|---|
| `active (running)` | Servicio ejecutándose |
| `active (exited)` | Se ejecutó y terminó correctamente (normal) |
| `inactive (dead)` | Detenido |
| `failed` | Falló al iniciar |

### Cómo funciona enable/disable

```bash
sudo systemctl enable nginx
# Crea: /etc/systemd/system/multi-user.target.wants/nginx.service → /usr/lib/systemd/system/nginx.service

sudo systemctl disable nginx
# Elimina ese enlace simbólico
```

`enable` crea un **enlace simbólico** que hace que systemd arranque el servicio automáticamente al iniciar el sistema. `disable` elimina ese enlace.

---

## 7. Instalación y configuración de Nginx

### ¿Qué es Nginx?

Nginx es un servidor web de alto rendimiento. Es uno de los más usados en producción a nivel mundial. En nuestro homelab sirve como:
- Punto de entrada web del homelab
- Muestra la página de inicio personalizada
- Base para aprender configuración de servidores web

### Instalación

```bash
sudo apt install nginx -y
```

### Verificación

```bash
systemctl status nginx
curl http://192.168.122.136
```

### Página de inicio personalizada

Se creó una página HTML personalizada con diseño oscuro minimalista que muestra:
- Estado del servidor (online/offline)
- Stack tecnológico del homelab
- Servicios activos y próximos
- Roadmap de certificaciones

**Ubicación del archivo:** `/var/www/html/index.html`

**Cómo se subió la página:**
```bash
# Desde Arch Linux
scp ~/Descargas/index.html yilmar@192.168.122.136:/tmp/

# Desde el servidor Ubuntu
sudo mv /tmp/index.html /var/www/html/index.html
```

**¿Por qué /var/www/html/?** Es el directorio raíz por defecto de Nginx en Ubuntu. Cualquier archivo aquí es accesible desde el navegador.

---

## 8. Logs del sistema con journalctl

### ¿Qué es journalctl?

`journalctl` es la herramienta para consultar el journal de systemd, que centraliza todos los logs del sistema y servicios.

### Comandos journalctl esenciales

```bash
journalctl -u nginx              # Logs de un servicio específico
journalctl -u nginx -f           # Logs en tiempo real (follow) - Ctrl+C para salir
journalctl -n 50                 # Últimas 50 líneas de todos los logs
journalctl --since today         # Logs de hoy
journalctl --since "1 hour ago"  # Logs de la última hora
journalctl -p err                # Solo errores
journalctl -u ssh                # Logs del servidor SSH
```

### Monitoreo en tiempo real

Una técnica profesional es abrir dos terminales SSH simultáneas:
- **Terminal 1:** `journalctl -u nginx -f` (escuchando)
- **Terminal 2:** `sudo systemctl restart nginx` (haciendo cambios)

Se pueden ver los logs aparecer en tiempo real mientras se hacen cambios en el sistema.

---

## 9. Scripts Bash de automatización

### ¿Qué es Bash scripting?

Un script Bash es un archivo de texto con comandos Linux que se ejecutan secuencialmente de forma automática. Permite automatizar tareas repetitivas.

### script: status.sh

Muestra un resumen del estado del servidor en un solo comando.

```bash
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
```

**Elementos del script:**
- `#!/bin/bash` → shebang: indica al sistema que use Bash para ejecutar el script
- `$(comando)` → sustitución de comandos: ejecuta el comando y pega su resultado
- `|` → pipe: pasa la salida de un comando al siguiente
- `&&` → "si el comando anterior tuvo éxito, ejecuta esto"
- `||` → "si el comando anterior falló, ejecuta esto"

**Cómo ejecutarlo:**
```bash
chmod +x ~/status.sh    # dar permisos de ejecución
./status.sh             # ejecutar
```

### script: monitor.sh

Monitorea los servicios y los reinicia automáticamente si caen.

```bash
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
```

**Elementos del script:**
- `SERVICIOS=("nginx" "ssh")` → array de servicios a monitorear
- `for SERVICIO in "${SERVICIOS[@]}"` → itera sobre cada elemento del array
- `>> $LOG` → agrega al archivo de log (no lo sobreescribe)
- `if ! systemctl is-active --quiet` → verifica si el servicio NO está activo

**Resultado al probar:**
```
[fecha] Iniciando monitoreo...
[fecha] ⚠️  nginx caído. Reiniciando...   ← detectó la caída
[fecha] ✅ nginx reiniciado.               ← lo recuperó solo
[fecha] ✅ ssh OK
```

### script: reporte.sh

Genera un reporte diario del estado del servidor guardado en log.

```bash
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
```

---

## 10. Automatización con Cron

### ¿Qué es Cron?

Cron es el planificador de tareas de Linux. Permite ejecutar scripts o comandos automáticamente en momentos específicos (cada X minutos, cada día, cada semana, etc.).

### Sintaxis de Cron

```
m  h  dom  mon  dow  comando
│  │   │    │    └── día de la semana (0-7, 0 y 7 = domingo)
│  │   │    └─────── mes (1-12)
│  │   └──────────── día del mes (1-31)
│  └──────────────── hora (0-23)
└─────────────────── minuto (0-59)

* = cualquier valor
*/5 = cada 5 unidades
```

### Cron jobs configurados

```bash
crontab -e    # editar cron jobs del usuario actual
crontab -l    # listar cron jobs actuales
```

| Cron job | Cuándo | Qué hace |
|---|---|---|
| `*/5 * * * * /home/yilmar/monitor.sh` | Cada 5 minutos | Verifica servicios y los reinicia si caen |
| `0 8 * * * /home/yilmar/reporte.sh` | Cada día a las 8am | Genera reporte del estado del servidor |

### Más ejemplos de sintaxis Cron

```
0 5 * * 1    → todos los lunes a las 5am
0 0 1 * *    → el primer día de cada mes a medianoche
*/10 * * * * → cada 10 minutos
0 */6 * * *  → cada 6 horas
```

---

## 11. Monitoreo de recursos con htop

### Instalación

```bash
sudo apt install htop -y
htop
```

### ¿Qué muestra htop?

- **CPU:** uso de cada núcleo en tiempo real
- **Mem:** uso de RAM
- **Swp:** uso de swap (memoria virtual en disco)
- **Tasks:** número de procesos en ejecución
- **Load average:** carga del sistema en 1, 5 y 15 minutos
- **Uptime:** tiempo que lleva encendido el servidor
- **Lista de procesos:** PID, usuario, CPU%, RAM%, comando

**Teclas útiles en htop:**
- `q` → salir
- `F6` → ordenar por columna
- `F9` → matar proceso
- `F4` → filtrar por nombre

---

## Resumen de servicios instalados

| Servicio | Puerto | Estado | Función |
|---|---|---|---|
| OpenSSH | 22 | ✅ Activo | Acceso remoto seguro |
| Nginx | 80 | ✅ Activo | Servidor web del homelab |
| Cron | - | ✅ Activo | Ejecuta scripts automáticamente |

## Acceso al servidor

```bash
# Desde Arch Linux
ssh yilmar@192.168.122.136

# Ver la página web
# Navegador → http://192.168.122.136
```

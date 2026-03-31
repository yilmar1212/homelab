# Fase 2 — Networking Lab: OPNsense Firewall

## ¿Qué es OPNsense y por qué lo usamos?

OPNsense es un firewall/router de código abierto basado en FreeBSD. Es usado en entornos empresariales reales para controlar el tráfico de red, crear VLANs, configurar VPNs y aplicar reglas de seguridad. Lo elegimos sobre pfSense porque:

- Es 100% gratuito sin validaciones online
- Tiene interfaz web moderna e intuitiva
- Hace exactamente lo mismo que pfSense para un homelab
- Es válido para preparar certificaciones como Network+ y CCNA

---

## Descarga e instalación de la ISO

### Descarga
Se descargó la ISO desde el sitio oficial de OPNsense:
- **URL:** https://opnsense.org/download/
- **Versión:** OPNsense 26.1.2
- **Arquitectura:** amd64
- **Tipo:** dvd (imagen ISO con instalador)
- **Mirror:** Colombia - Ventura Systems (más cercano geográficamente)

El archivo descargado viene comprimido en formato `.bz2`. Se descomprimió con:

```bash
cd ~/Descargas
bunzip2 OPNsense-*.iso.bz2
```

**¿Por qué descomprimir?** QEMU/KVM necesita el archivo `.iso` sin comprimir para poder usarlo como medio de arranque virtual.

---

## Creación de la VM en Virt-Manager

### Configuración de la VM

| Parámetro | Valor | Motivo |
|---|---|---|
| Sistema operativo | FreeBSD 14 | OPNsense está basado en FreeBSD |
| RAM | 1024 MB | OPNsense es ligero, con 1GB funciona bien |
| CPUs | 1 | Suficiente para un firewall virtual |
| Disco | 20 GB | OPNsense ocupa ~4GB, el resto es para logs |

**¿Por qué FreeBSD y no Linux?** OPNsense usa el kernel de FreeBSD internamente. Seleccionamos FreeBSD en Virt-Manager para que QEMU optimice la emulación correctamente.

---

## Instalación de OPNsense

### Proceso de instalación

1. **Tipo de instalación:** Install (ZFS)
   - ZFS es un sistema de archivos moderno con checksums, snapshots y mejor integridad de datos que UFS
   - Recomendado para servidores aunque tenga menos RAM

2. **Virtual Device type:** Stripe
   - Para una sola VM con un disco, Stripe es la opción correcta
   - Mirror/RAID se usaría si hubiera múltiples discos físicos

3. **Disco:** vtbd0 (VirtIO Block Device)
   - El disco virtual de 20GB que creamos en Virt-Manager

4. **Contraseña root:** configurada durante la instalación
   - Root es el superusuario de FreeBSD/OPNsense

5. **Versión:** pfSense CE 2.8.1 → OPNsense 26.1.2
   - Se intentó primero con pfSense pero falló por validación online de Netgate
   - OPNsense no tiene este problema

---

## Configuración de red (dos interfaces)

### ¿Por qué necesitamos dos interfaces?

OPNsense funciona como firewall entre dos redes:

```
Internet/WAN ←→ [OPNsense] ←→ LAN/red interna
```

En nuestro caso:
- **WAN (vtnet0):** conectada a la red virtual de KVM (`192.168.122.x`)
- **LAN (vtnet1):** también en la red de KVM para poder acceder al panel web desde Arch

La segunda interfaz se agregó desde Virt-Manager → Añadir hardware → Red → Red virtual 'default' : NAT.

### Asignación de interfaces desde consola

Desde el menú de OPNsense (opción 1 - Assign interfaces):

```
WAN → vtnet0   (primera interfaz, conectada por defecto)
LAN → vtnet1   (segunda interfaz que agregamos)
```

### Configuración de IP de la LAN

Para que la LAN sea accesible desde Arch (que está en `192.168.122.x`), se configuró:

- **IP:** `192.168.122.200`
- **Máscara:** `/24` (equivale a `255.255.255.0`)
- **Gateway:** ninguno (la LAN no necesita gateway)
- **DHCP:** desactivado (IP estática)

Esto se hizo desde el menú de OPNsense (opción 2 - Set interface IP address).

### Resultado final de interfaces

| Interfaz | Dispositivo | IP | Función |
|---|---|---|---|
| WAN | vtnet0 | 192.168.122.87/24 (DHCP) | Salida a internet |
| LAN | vtnet1 | 192.168.122.200/24 (estática) | Acceso al panel web |

---

## Acceso al panel web

OPNsense tiene una interfaz web completa accesible desde el navegador:

```
https://192.168.122.200
```

- **Usuario:** root
- **Contraseña:** la configurada durante la instalación
- **Protocolo:** HTTPS (certificado autofirmado — normal en redes locales)

### Configuración inicial (Wizard)

Durante el wizard se configuró:
- **Hostname:** OPNsense
- **Timezone:** America/Bogota
- **WAN type:** DHCP
- **Block RFC1918:** desactivado (necesario porque usamos red privada de KVM)
- **Block bogon networks:** desactivado (mismo motivo)

**¿Por qué desactivar Block RFC1918?** RFC1918 define los rangos de IPs privadas (192.168.x.x, 10.x.x.x, 172.16.x.x). En un entorno real con internet, estas reglas protegen contra spoofing. En nuestra red virtual de KVM, toda la red ES privada, así que bloquearla impediría el funcionamiento correcto.

---

## Topología actual del homelab

```
┌─────────────────────────────────────────┐
│           Arch Linux (Host)             │
│         192.168.122.1 (KVM)             │
│                                         │
│  ┌──────────────────────────────────┐   │
│  │      Red virtual KVM (NAT)       │   │
│  │        192.168.122.0/24          │   │
│  │                                  │   │
│  │  ┌─────────────┐  ┌───────────┐  │   │
│  │  │   Ubuntu    │  │ OPNsense  │  │   │
│  │  │   Server    │  │ Firewall  │  │   │
│  │  │ .136 (SSH)  │  │ .200 (Web)│  │   │
│  │  │  Nginx :80  │  │ WAN: .87  │  │   │
│  │  └─────────────┘  └───────────┘  │   │
│  └──────────────────────────────────┘   │
└─────────────────────────────────────────┘
```

---

## Comandos y verificaciones clave

```bash
# Verificar interfaces desde consola OPNsense
# Opción 1: Assign interfaces
# Opción 2: Set interface IP address

# Verificar conectividad desde OPNsense
# Opción 7: Ping host

# Acceder al panel web desde Arch
# Abrir navegador → https://192.168.122.200

# Ver interfaces en panel web
# Interfaces → Overview
```

---

## Próximos pasos con OPNsense

- Configurar reglas de firewall (permitir/denegar tráfico)
- Crear VLANs para segmentar la red
- Configurar VPN con WireGuard
- Monitoreo de tráfico de red

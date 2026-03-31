# Setup: KVM/QEMU en Arch Linux

## Hardware requerido

- CPU con soporte de virtualización (Intel VT-x o AMD-V)
- Mínimo 8GB de RAM (recomendado 16GB+)
- Mínimo 100GB de espacio libre en disco

## Verificar soporte de virtualización

```bash
# Verificar que el CPU soporta virtualización
grep -E 'vmx|svm' /proc/cpuinfo

# vmx = Intel VT-x
# svm = AMD-V

# Verificar módulos KVM cargados
lsmod | grep kvm
```

## Instalación completa

```bash
# 1. Instalar paquetes base
sudo pacman -S qemu-desktop virt-manager libvirt dnsmasq

# 2. Instalar paquetes de red
sudo pacman -S bridge-utils iptables-nft dmidecode

# 3. Habilitar e iniciar el servicio
sudo systemctl enable --now libvirtd

# 4. Agregar usuario al grupo libvirt
sudo usermod -aG libvirt $(whoami)
newgrp libvirt

# 5. Iniciar y persistir la red virtual
sudo virsh net-start default
sudo virsh net-autostart default

# 6. Verificar que todo funciona
sudo virsh net-list --all
lsmod | grep kvm
```

## Solución de problemas comunes

### Error: "No es capaz de crear puente virbr0"

```bash
# Solución: instalar paquetes faltantes y reiniciar
sudo pacman -S bridge-utils iptables-nft dmidecode
sudo reboot
sudo virsh net-start default
```

### Error: "xterm-kitty: unknown terminal type" en SSH

```bash
# Solución: exportar tipo de terminal compatible
export TERM=xterm-256color

# Para que sea permanente
echo 'export TERM=xterm-256color' >> ~/.bashrc
```

### Error: "The module tun not found" o "bridge not found"

Indica que el kernel en ejecución no coincide con los módulos instalados. Solución: reiniciar el sistema.

```bash
# Verificar versión del kernel en ejecución
uname -r

# Verificar módulos instalados
ls /lib/modules/

# Si no coinciden, reiniciar
sudo reboot
```

## Notas importantes

- Las VMs se guardan en `/var/lib/libvirt/images/` por defecto
- La red virtual usa el rango `192.168.122.0/24`
- El gateway de la red virtual es `192.168.122.1` (el host Arch)
- Las VMs obtienen IPs en el rango `192.168.122.2 - 192.168.122.254`

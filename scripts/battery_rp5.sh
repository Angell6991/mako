#!/bin/bash

# Detectar usuario y directorio HOME
CURRENT_USER=$(id -un)
CURRENT_UID=$(id -u)
CURRENT_HOME=$(getent passwd "$CURRENT_USER" | cut -d: -f6)

export HOME="$CURRENT_HOME"
export USER="$CURRENT_USER"

# Detectar entorno gráfico
export XDG_RUNTIME_DIR="/run/user/$CURRENT_UID"
export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"

# Detectar automáticamente Wayland
export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-0}"

# PipeWire
export PIPEWIRE_REMOTE="$XDG_RUNTIME_DIR/pipewire-0"


# Ruta del programa Python
PYTHON_SCRIPT="$HOME/.config/mako/scripts/INA219_Battery_RP5.py"

# Archivos de control
ctl_batt_full="/tmp/battery_full"
ctl_batt_dis="/tmp/battery_dischar"

# Archivo de sonido
sound="$HOME/.config/mako/scripts/songs/notify.mp3"

# Leer información del INA219
battery_info=$(python3 "$PYTHON_SCRIPT")

# Comprobar información recibida
if [[ ! "$battery_info" =~ ^([0-9]+)%[[:space:]]*-[[:space:]]*(CHARGE|DISCHARGE)$ ]]; then
     exit 1
fi

battery="${BASH_REMATCH[1]}"
status="${BASH_REMATCH[2]}"

# BATERÍA CARGANDO
if [ "$status" = "CHARGE" ]; then

     # Restablecer aviso de batería baja
     rm -f "$ctl_batt_dis"

     # Batería al 100%
     if [ "$battery" -ge 100 ] && [ ! -f "$ctl_batt_full" ]; then

         notify-send "󱈑 Battery: $battery%" "full charge"

         ffplay -nodisp -autoexit "$sound"

         touch "$ctl_batt_full"
     fi

 # BATERÍA DESCARGANDO
elif [ "$status" = "DISCHARGE" ]; then

     # Restablecer aviso de batería llena
     rm -f "$ctl_batt_full"

     # Batería al 20% o menos
     if [ "$battery" -le 25 ] && [ ! -f "$ctl_batt_dis" ]; then

         notify-send "󰁻 Battery: $battery%" "low battery level"

         ffplay -nodisp -autoexit "$sound"

         touch "$ctl_batt_dis"
     fi

fi


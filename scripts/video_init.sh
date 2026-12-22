#!/bin/bash

# Directorio donde se guardan las grabaciones
DIR="$HOME/Images/capturas"

# Crear directorio si no existe
mkdir -p "$DIR"

# Comprobar si wf-recorder está activo
if pgrep -x wf-recorder > /dev/null; then

    # Detener grabación
    killall -INT wf-recorder

    # Notificación
    notify-send "󰕨  Stop screen recording:" "$DIR"

else

    # Notificación
    notify-send "  Recording screen:" "$DIR"

    # Espera para iniciar
    sleep 6

    # Comprobar nuevamente por si se inició otra grabación
    if ! pgrep -x wf-recorder > /dev/null; then

        # Iniciar grabación
        wf-recorder -f "$DIR/$(date +%Y-%m-%d_%H-%M-%S).mp4"

    fi

fi

### ------ para ver el video usar mpv

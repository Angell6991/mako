#!/bin/bash

###---------- RAM en uso
RAM=$(free | awk '/Mem:/ {
    printf "%.2f GB | %.0f%%",
    $3/1024/1024, ($3/$2)*100
}')

###---------- CPU en uso
CPU=$(top -bn1 | awk '/Cpu\(s\)/ {
    printf "%.0f%%", 100-$8
    exit
}')

###---------- Temperatura CPU
TEMP=$(cat /sys/class/thermal/thermal_zone0/temp | awk '{printf "%.1f °C", $1/1000}')

###---------- Mostrar resultados
echo "󰻠  ${CPU:-No disponible} | 󱠇  ${TEMP:-No disponible}"
echo "  $RAM"


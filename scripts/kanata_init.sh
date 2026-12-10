#!/bin/bash

###------- Kanata está ejecutándose. Cerrando
if pgrep -x kanata > /dev/null; then
    pkill -x kanata
    notify-send "󰌌  kanata:" "kill" 

###------- Kanata no está ejecutándose. Iniciando.
else
    kanata -c ~/.config/kanata.kbd & disown &, 
    notify-send "󰌌  kanata:" "init kill" 
fi

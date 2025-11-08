#!/bin/bash
# Detecta si Wofi está abierto y devuelve el ícono correspondiente

if pgrep -x "wofi" > /dev/null; then
  echo '{"text":"","class":"active","tooltip":"Wofi abierto"}'
else
  echo '{"text":"","class":"inactive","tooltip":"Abrir Wofi"}'
fi

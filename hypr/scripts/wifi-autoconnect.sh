#!/bin/bash
# Script: wifi-autoconnect.sh
# Autor: Camila Vertiz Asmat
# Propósito: conectar automáticamente ambas interfaces Wi-Fi al iniciar sesión

# Esperar unos segundos para que NetworkManager esté completamente cargado
sleep 5

# Asegurar que el servicio NetworkManager esté activo
nm-online -q || exit 1

# Conectar las interfaces a sus respectivas redes
nmcli device wifi connect "Nalas_House" ifname wlp0s20f3 >/dev/null 2>&1
nmcli device wifi connect "Nalas_House 5Ghz 1" ifname wlp0s20f0u3 >/dev/null 2>&1

# Mensaje opcional de confirmación en los logs
logger "wifi-autoconnect: conexiones Wi-Fi iniciadas correctamente."


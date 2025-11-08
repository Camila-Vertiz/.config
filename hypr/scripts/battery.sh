#!/bin/bash
# 🔋 Battery alert script for Hyprland + swaync
# Camila Vertiz setup — final version with auto debug

# === CONFIG ===
WARNING_LEVEL=20
CRITICAL_LEVEL=15
BATTERY=$(ls /sys/class/power_supply/ | grep -m1 BAT)

# === ENTORNO PARA NOTIFY-SEND (requerido si corre como servicio Hyprland) ===
export DISPLAY=:0
export XDG_RUNTIME_DIR="/run/user/$(id -u)"
export DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u)/bus"

# === INFO DE BATERÍA ===
BATTERY_LEVEL=$(cat /sys/class/power_supply/$BATTERY/capacity 2>/dev/null)
BATTERY_STATUS=$(cat /sys/class/power_supply/$BATTERY/status 2>/dev/null)

# === FLAGS TEMPORALES ===
TMP_DIR="/tmp"
WARN_FILE="$TMP_DIR/battery_warn"
CRIT_FILE="$TMP_DIR/battery_crit"

# === DEBUG MODE ===
echo "🔍 DEBUG:"
echo "BATTERY=$BATTERY"
echo "BATTERY_LEVEL=$BATTERY_LEVEL"
echo "BATTERY_STATUS=$BATTERY_STATUS"
echo "DISPLAY=$DISPLAY"
echo "XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR"
echo "DBUS_SESSION_BUS_ADDRESS=$DBUS_SESSION_BUS_ADDRESS"
echo

# === VALIDACIONES ===
if [[ -z "$BATTERY_LEVEL" ]]; then
    echo "⚠️ No se pudo leer el nivel de batería"
    exit 1
fi

if [[ "$BATTERY_STATUS" != "Discharging" ]]; then
    echo "⚡ Cargando — no se muestran alertas"
    rm -f "$WARN_FILE" "$CRIT_FILE"
    exit 0
fi

# === FUNCIONES ===
show_notification() {
    local urgency=$1
    local title=$2
    local body=$3
    notify-send -u "$urgency" -i battery "$title" "$body"
}

# === ALERTAS ===
if [[ "$BATTERY_LEVEL" -le $CRITICAL_LEVEL && ! -f $CRIT_FILE ]]; then
    echo "🚨 CRÍTICO ($BATTERY_LEVEL%)"
    show_notification critical "⚠️ Batería crítica" "Tu batería está al ${BATTERY_LEVEL}%.\nConecta el cargador pronto."
    touch "$CRIT_FILE"

elif [[ "$BATTERY_LEVEL" -le $WARNING_LEVEL && ! -f $WARN_FILE ]]; then
    echo "🔋 ADVERTENCIA ($BATTERY_LEVEL%)"
    show_notification normal "🔋 Batería baja" "Tu batería está al ${BATTERY_LEVEL}%. Conecta el cargador."
    touch "$WARN_FILE"

else
    echo "✅ Sin alertas (${BATTERY_LEVEL}%)"
fi


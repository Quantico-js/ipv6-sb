#!/bin/bash

# Generisches DynDNS IPv6 Update Skript
# Ausführbar machen: chmod +x dyndns-ipv6-generic.sh

# Konfiguration - Bitte anpassen!
DYNDNS_PROVIDER="your-provider.com"  # z.B. noip.com, dyndns.org, freedns.afraid.org
USERNAME="your-username"
PASSWORD="your-password"
HOSTNAME="your-hostname"
UPDATE_INTERVAL=300  # 5 Minuten

# IPv6 Interface (meist eth0, ens33, oder wlan0)
INTERFACE="eth0"

# Log-Datei
LOG_FILE="/var/log/dyndns-ipv6.log"

echo "Generischer DynDNS IPv6 Update Service gestartet..."
echo "Provider: $DYNDNS_PROVIDER"
echo "Hostname: $HOSTNAME"
echo "Interface: $INTERFACE"
echo "Update-Intervall: $UPDATE_INTERVAL Sekunden"
echo "Log-Datei: $LOG_FILE"
echo ""

# Log-Funktion
log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

# IPv6 Adresse ermitteln
get_ipv6_address() {
    local ipv6_addr
    
    # Verschiedene Methoden versuchen
    ipv6_addr=$(ip -6 addr show dev "$INTERFACE" scope global | grep -oE '([0-9a-fA-F]{0,4}:){1,7}[0-9a-fA-F]{0,4}' | head -1)
    
    if [ -z "$ipv6_addr" ]; then
        # Alternative: Alle globalen IPv6 Adressen
        ipv6_addr=$(ip -6 addr show scope global | grep -oE '([0-9a-fA-F]{0,4}:){1,7}[0-9a-fA-F]{0,4}' | head -1)
    fi
    
    echo "$ipv6_addr"
}

# DynDNS Update senden
send_dyndns_update() {
    local ipv6_addr="$1"
    local update_url=""
    
    case "$DYNDNS_PROVIDER" in
        "noip.com"|"no-ip.com")
            update_url="http://$USERNAME:$PASSWORD@dynupdate.no-ip.com/nic/update?hostname=$HOSTNAME&myip=$ipv6_addr"
            ;;
        "dyndns.org")
            update_url="http://$USERNAME:$PASSWORD@members.dyndns.org/nic/update?hostname=$HOSTNAME&myip=$ipv6_addr"
            ;;
        "freedns.afraid.org")
            update_url="http://freedns.afraid.org/dynamic/update.php?$PASSWORD"
            ;;
        "duckdns.org")
            update_url="https://www.duckdns.org/update?domains=$HOSTNAME&token=$PASSWORD&ipv6=$ipv6_addr"
            ;;
        *)
            # Generischer Fall
            update_url="http://$USERNAME:$PASSWORD@$DYNDNS_PROVIDER/nic/update?hostname=$HOSTNAME&myip=$ipv6_addr"
            ;;
    esac
    
    log_message "Sende Update an: $DYNDNS_PROVIDER"
    local response=$(curl -s "$update_url")
    log_message "Antwort: $response"
    
    return $?
}

# Hauptschleife
log_message "DynDNS IPv6 Service gestartet"

while true; do
    log_message "Prüfe IPv6 Adresse..."
    
    # Aktuelle IPv6 Adresse ermitteln
    CURRENT_IPV6=$(get_ipv6_address)
    
    if [ ! -z "$CURRENT_IPV6" ]; then
        log_message "Aktuelle IPv6: $CURRENT_IPV6"
        
        # DynDNS Update senden
        if send_dyndns_update "$CURRENT_IPV6"; then
            log_message "DynDNS Update erfolgreich gesendet"
        else
            log_message "Fehler beim DynDNS Update"
        fi
    else
        log_message "Keine IPv6 Adresse gefunden"
    fi
    
    log_message "Warte $UPDATE_INTERVAL Sekunden bis zum nächsten Update..."
    sleep $UPDATE_INTERVAL
done 
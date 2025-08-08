#!/bin/bash

# IPv6 Bridge Network erstellen
# Ausführbar machen: chmod +x create-ipv6-network.sh

# Standardwerte
NETWORK_NAME="ipv6_network"
IPV4_SUBNET="172.20.0.0/16"
IPV4_GATEWAY="172.20.0.1"

echo "=== IPv6 Bridge Network erstellen ==="
echo ""

# Prüfe ob als Root ausgeführt
if [ "$EUID" -ne 0 ]; then
    echo "Bitte führen Sie dieses Skript als Root aus (sudo)"
    exit 1
fi

# IPv6 Status prüfen
if ! ip -6 addr show scope global | grep -q "inet6"; then
    echo "✗ Keine IPv6 Verbindung gefunden"
    echo "   Führen Sie zuerst setup-ipv6-docker.sh aus"
    exit 1
fi

# Aktuelle IPv6 Adresse ermitteln
CURRENT_IPV6=$(ip -6 addr show scope global | grep -oE '([0-9a-fA-F]{0,4}:){1,7}[0-9a-fA-F]{0,4}' | head -1)
PREFIX=$(echo $CURRENT_IPV6 | cut -d: -f1-4)

echo "Erkannte IPv6 Adresse: $CURRENT_IPV6"
echo "Verwendeter Prefix: $PREFIX::/64"
echo ""

# Netzwerk-Name abfragen
read -p "Netzwerk-Name [$NETWORK_NAME]: " input_name
NETWORK_NAME=${input_name:-$NETWORK_NAME}

# IPv4 Subnet abfragen
read -p "IPv4 Subnet [$IPV4_SUBNET]: " input_ipv4
IPV4_SUBNET=${input_ipv4:-$IPV4_SUBNET}

# IPv4 Gateway abfragen
read -p "IPv4 Gateway [$IPV4_GATEWAY]: " input_gateway
IPV4_GATEWAY=${input_gateway:-$IPV4_GATEWAY}

echo ""
echo "Erstelle Network: $NETWORK_NAME"
echo "IPv4: $IPV4_SUBNET (Gateway: $IPV4_GATEWAY)"
echo "IPv6: $PREFIX::/64 (Gateway: $PREFIX::1)"
echo ""

# Bestehendes Network löschen falls vorhanden
if docker network ls | grep -q "$NETWORK_NAME"; then
    echo "Lösche bestehendes Network '$NETWORK_NAME'..."
    docker network rm "$NETWORK_NAME"
fi

# Neues Network erstellen
echo "Erstelle neues IPv6 Network..."
docker network create \
  --driver bridge \
  --ipv6 \
  --subnet="$IPV4_SUBNET" \
  --gateway="$IPV4_GATEWAY" \
  --subnet="$PREFIX::/64" \
  --gateway="$PREFIX::1" \
  "$NETWORK_NAME"

if [ $? -eq 0 ]; then
    echo ""
    echo "✓ Network '$NETWORK_NAME' erfolgreich erstellt!"
    echo ""
    echo "Network Details:"
    docker network inspect "$NETWORK_NAME" | grep -A 10 -B 5 "IPAM"
else
    echo "✗ Fehler beim Erstellen des Networks"
    exit 1
fi 
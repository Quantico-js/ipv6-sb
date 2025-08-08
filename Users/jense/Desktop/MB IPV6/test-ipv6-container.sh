#!/bin/bash

# Test IPv6 Container
# Ausführbar machen: chmod +x test-ipv6-container.sh

echo "=== IPv6 Container Test ==="
echo ""

# Prüfe ob Docker läuft
if ! docker info > /dev/null 2>&1; then
    echo "✗ Docker läuft nicht. Starten Sie Docker zuerst."
    exit 1
fi

# Verfügbare IPv6 Networks anzeigen
echo "Verfügbare IPv6 Networks:"
docker network ls --filter "driver=bridge" | grep -E "(ipv6|IPV6)" || echo "Keine IPv6 Networks gefunden"
echo ""

# Test-Container starten
echo "Starte Test-Container..."
docker run -d --name ipv6-test \
  --network ipv6_bridge_network \
  --rm \
  alpine:latest \
  sleep 300

if [ $? -eq 0 ]; then
    echo "✓ Test-Container gestartet"
    
    # Container IPv6 Adresse anzeigen
    echo ""
    echo "Container IPv6 Adresse:"
    docker exec ipv6-test ip -6 addr show
    
    # IPv6 Konnektivität testen
    echo ""
    echo "IPv6 Konnektivität testen..."
    if docker exec ipv6-test ping6 -c 3 google.com > /dev/null 2>&1; then
        echo "✓ IPv6 Internetverbindung funktioniert"
    else
        echo "✗ IPv6 Internetverbindung funktioniert nicht"
    fi
    
    # Container stoppen
    echo ""
    echo "Stoppe Test-Container..."
    docker stop ipv6-test
    
else
    echo "✗ Fehler beim Starten des Test-Containers"
    exit 1
fi

echo ""
echo "IPv6 Test abgeschlossen!" 
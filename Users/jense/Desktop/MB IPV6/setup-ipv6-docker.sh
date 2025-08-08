#!/bin/bash

# Generisches IPv6 Setup für Docker
# Ausführbar machen: chmod +x setup-ipv6-docker.sh

echo "=== Generisches IPv6 Setup für Docker ==="
echo ""

# Prüfe ob als Root ausgeführt
if [ "$EUID" -ne 0 ]; then
    echo "Bitte führen Sie dieses Skript als Root aus (sudo)"
    exit 1
fi

# IPv6 aktivieren
echo "1. Aktiviere IPv6..."
echo 'net.ipv6.conf.all.disable_ipv6 = 0' >> /etc/sysctl.conf
echo 'net.ipv6.conf.default.disable_ipv6 = 0' >> /etc/sysctl.conf
echo 'net.ipv6.conf.lo.disable_ipv6 = 0' >> /etc/sysctl.conf
echo 'net.ipv6.conf.all.autoconf = 1' >> /etc/sysctl.conf
echo 'net.ipv6.conf.all.accept_ra = 2' >> /etc/sysctl.conf
echo 'net.ipv6.conf.all.forwarding = 1' >> /etc/sysctl.conf

# Sysctl neu laden
sysctl -p

echo "2. Prüfe IPv6 Verbindung..."
sleep 3

# IPv6 Status prüfen
if ip -6 addr show scope global | grep -q "inet6"; then
    echo "✓ IPv6 ist aktiv und verfügbar"
    
    # Aktuelle IPv6 Adresse anzeigen
    CURRENT_IPV6=$(ip -6 addr show scope global | grep -oE '([0-9a-fA-F]{0,4}:){1,7}[0-9a-fA-F]{0,4}' | head -1)
    echo "   Aktuelle IPv6: $CURRENT_IPV6"
    
    # Prefix extrahieren
    PREFIX=$(echo $CURRENT_IPV6 | cut -d: -f1-4)
    echo "   Verwendeter Prefix: $PREFIX::/64"
    
else
    echo "✗ Keine IPv6 Verbindung gefunden"
    echo "   Bitte prüfen Sie Ihre IPv6-Konfiguration"
    exit 1
fi

echo ""
echo "3. Docker IPv6 aktivieren..."

# Docker Daemon Konfiguration aktualisieren
if [ -f "/etc/docker/daemon.json" ]; then
    echo "   Backup der bestehenden Docker Konfiguration..."
    cp /etc/docker/daemon.json /etc/docker/daemon.json.backup
fi

# Neue Konfiguration erstellen
cat > /etc/docker/daemon.json << EOF
{
  "ipv6": true,
  "experimental": true,
  "ip6tables": true,
  "userland-proxy": false,
  "iptables": true,
  "storage-driver": "overlay2",
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  },
  "default-address-pools": [
    {
      "base": "172.20.0.0/16",
      "size": 24
    }
  ]
}
EOF

echo "   Docker Daemon Konfiguration aktualisiert"

echo ""
echo "4. Docker neu starten..."
systemctl restart docker

echo ""
echo "5. IPv6 Network erstellen..."
docker network create \
  --driver bridge \
  --ipv6 \
  --subnet=172.20.0.0/16 \
  --gateway=172.20.0.1 \
  --subnet=$PREFIX::/64 \
  --gateway=$PREFIX::1 \
  ipv6_bridge_network

echo ""
echo "6. Setup abgeschlossen!"
echo "   Docker Network: ipv6_bridge_network"
echo "   IPv6 Prefix: $PREFIX::/64"
echo ""
echo "Sie können jetzt Container mit IPv6-Unterstützung starten!" 
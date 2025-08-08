# Native IPv6 mit Docker

Dieses Setup ermöglicht es Ihnen, Docker mit nativer IPv6-Unterstützung zu betreiben, IPv6 Bridge-Networks zu erstellen und DynDNS über IPv6 zu nutzen.

## Übersicht

- **Docker Daemon IPv6**: Native IPv6-Unterstützung im Docker Daemon
- **IPv6 Bridge Networks**: Erstellen und verwalten von IPv6-Netzwerken
- **DynDNS IPv6**: Automatische DNS-Updates über IPv6
- **Container Tests**: Überprüfung der IPv6-Funktionalität

## Schnellstart

### 1. Setup ausführbar machen
```bash
chmod +x *.sh
```

### 2. IPv6 Setup ausführen
```bash
sudo ./setup-ipv6-docker.sh
```

### 3. IPv6 Network erstellen
```bash
sudo ./create-ipv6-network.sh
```

### 4. IPv6 Container testen
```bash
./test-ipv6-container.sh
```

## Dateien im Überblick

### Setup und Konfiguration
- **`setup-ipv6-docker.sh`**: Hauptsetup-Skript für IPv6 mit Docker
- **`docker-daemon-ipv6.json`**: Docker Daemon IPv6-Konfiguration
- **`create-ipv6-network.sh`**: Erstellen von IPv6 Bridge Networks

### DynDNS
- **`dyndns-ipv6-generic.sh`**: Generischer DynDNS IPv6-Update Service

### Tests
- **`test-ipv6-container.sh`**: Test der IPv6-Container-Funktionalität

## Detaillierte Anleitung

### 1. IPv6 Setup

Das Hauptsetup-Skript führt folgende Schritte aus:
- Aktiviert IPv6 im System
- Konfiguriert Docker für IPv6
- Erstellt ein Standard-IPv6-Network
- Startet Docker neu

```bash
sudo ./setup-ipv6-docker.sh
```

### 2. IPv6 Networks erstellen

Erstellen Sie benutzerdefinierte IPv6-Networks:

```bash
sudo ./create-ipv6-network.sh
```

Das Skript fragt nach:
- Netzwerk-Name
- IPv4 Subnet
- IPv4 Gateway
- IPv6 wird automatisch erkannt

### 3. DynDNS konfigurieren

Bearbeiten Sie `dyndns-ipv6-generic.sh`:

```bash
nano dyndns-ipv6-generic.sh
```

Setzen Sie:
- `DYNDNS_PROVIDER`: Ihren DynDNS-Anbieter
- `USERNAME`: Ihren Benutzernamen
- `PASSWORD`: Ihr Passwort
- `HOSTNAME`: Ihren Hostnamen
- `INTERFACE`: Ihr Netzwerk-Interface

### 4. DynDNS Service starten

```bash
./dyndns-ipv6-generic.sh
```

### 5. Als Systemdienst einrichten (optional)

```bash
sudo cp dyndns-ipv6-generic.sh /usr/local/bin/
sudo nano /etc/systemd/system/dyndns-ipv6.service
```

Service-Datei:
```ini
[Unit]
Description=DynDNS IPv6 Update Service
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/dyndns-ipv6-generic.sh
Restart=always
User=root

[Install]
WantedBy=multi-user.target
```

Aktivieren:
```bash
sudo systemctl enable dyndns-ipv6.service
sudo systemctl start dyndns-ipv6.service
```

## Container mit IPv6 starten

### Einfacher Container
```bash
docker run -d --name mein-container \
  --network ipv6_bridge_network \
  nginx:alpine
```

### Mit Docker Compose
```yaml
version: '3.8'
services:
  mein-service:
    image: nginx:alpine
    networks:
      - ipv6_bridge_network

networks:
  ipv6_bridge_network:
    external: true
```

## Troubleshooting

### IPv6 nicht verfügbar
```bash
# IPv6 Status prüfen
ip -6 addr show

# Sysctl prüfen
sysctl net.ipv6.conf.all.disable_ipv6
```

### Docker IPv6 Probleme
```bash
# Docker Info
docker info | grep -i ipv6

# Network Details
docker network inspect ipv6_bridge_network

# Docker Logs
sudo journalctl -u docker
```

### DynDNS Probleme
```bash
# Log-Datei prüfen
tail -f /var/log/dyndns-ipv6.log

# Manueller Test
curl -6 "http://your-provider.com/nic/update?hostname=test&myip=::1"
```

## Unterstützte DynDNS-Provider

- **No-IP**: `noip.com`, `no-ip.com`
- **DynDNS**: `dyndns.org`
- **FreeDNS**: `freedns.afraid.org`
- **DuckDNS**: `duckdns.org`
- **Generisch**: Andere Provider über generische URL

## Firewall-Konfiguration

Für IPv6-Container benötigen Sie möglicherweise Firewall-Regeln:

```bash
# IPv6 Forwarding aktivieren
echo 'net.ipv6.conf.all.forwarding = 1' >> /etc/sysctl.conf
sysctl -p

# UFW IPv6 aktivieren (falls UFW verwendet wird)
ufw allow from 2001:db8::/64
```

## Monitoring

### IPv6 Status
```bash
# Alle IPv6 Adressen
ip -6 addr show

# IPv6 Routing
ip -6 route show

# IPv6 Neighbors
ip -6 neigh show
```

### Docker IPv6
```bash
# IPv6 Networks
docker network ls --filter "driver=bridge"

# Container IPv6 Adressen
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPv6Address}}{{end}}' container-name
```

## Support

Bei Problemen prüfen Sie:
1. System Logs: `sudo journalctl -f`
2. Docker Logs: `sudo journalctl -u docker`
3. IPv6 Status: `ip -6 addr show`
4. Network Details: `docker network inspect network-name` 
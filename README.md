# 🐳 Enshrouded Dedicated Server - GNP Standard

## 📌 Description

Image Docker dédiée au serveur **Enshrouded**, entièrement standardisée pour l'écosystème **GameNodePanel (GNP)**.

Cette image permet de déployer facilement un serveur Enshrouded sous Linux via **Wine + SteamCMD**, avec gestion automatique de l'installation, des mises à jour, de la configuration et de l'environnement Wine/Xvfb.

---

## 📌 Informations serveur (sources officielles)

| Élément | Valeur |
|---|---|
| Jeu | Enshrouded (Keen Games) |
| Steam AppID (serveur dédié) | `2278520` |
| Linux natif | ❌ Non (Windows-only → Wine) |
| Runtime Docker | Wine + Xvfb |
| Exécutable | `enshrouded_server.exe` |
| Config | `enshrouded_server.json` (généré) |
| Port game | `15636/udp` |
| Port query | `15637/udp` |
| Joueurs max | **16** (limite jouée par le jeu) |
| Download SteamCMD | anonyme ✓ |

> Sources : guides officiels/hébergeurs (RedSwitches, IONOS, ZAP-Hosting) + dépôt `mornedhels/enshrouded-server`. La config se fait par `enshrouded_server.json` à la racine du serveur.

---

## 🚀 Features

- ✅ Installation automatique via SteamCMD
- ✅ Support Wine + Xvfb avec wait loop fiable (jusqu'à 30s)
- ✅ Génération automatique de `enshrouded_server.json` depuis les variables d'environnement
- ✅ Mise à jour automatique du serveur
- ✅ Gestion PUID / PGID pour les permissions de volumes
- ✅ Configuration dynamique via variables `GNP_*`
- ✅ Logs propres au format GNP
- ✅ Healthcheck Docker intégré
- ✅ Structure standardisée pour tous les jeux GNP
- ✅ Compatible Docker, VPS et serveur dédié

---

## 📁 Structure GNP

```txt
/opt/steamcmd         -> SteamCMD (persistant)
/opt/games/server     -> Fichiers du serveur Enshrouded
/opt/games/config     -> Copie externe lisible de enshrouded_server.json
/opt/wine             -> Environnement Wine
/home/gnp             -> HOME utilisateur SteamCMD/Wine
/tmp/dumps            -> Minidumps SteamCMD / Wine
```

---

## ⚙️ Variables d'environnement (GNP)

### 🔧 Général

```env
GNP_TZ=Europe/Paris
GNP_PUID=1000
GNP_PGID=1000
```

---

### 📦 Steam

```env
GNP_INSTALL_DIR=/opt/games/server
GNP_STEAM_APP_ID=2278520
GNP_STEAM_USER=anonymous
GNP_STEAM_PASSWORD=

GNP_GAME_UPDATE=true
GNP_VALIDATE_FILES=false
```

> `GNP_VALIDATE_FILES=false` par défaut pour éviter une validation complète à chaque redémarrage.

---

### 🎮 Serveur Enshrouded

```env
GNP_SERVER_NAME=GNP Enshrouded Server
GNP_SERVER_PASSWORD=
GNP_MAX_PLAYERS=16
```

> ⚠️ La limite officielle du jeu est **16 joueurs maximum**. Toute valeur supérieure sera ignorée par le serveur.

---

### 🌐 Réseau

```env
GNP_GAME_PORT=15636
GNP_QUERY_PORT=15637
```

Ports à publier :

```txt
15636/udp  -> Game Port
15637/udp  -> Query Port
```

---

### 🧠 Wine / Display

```env
GNP_USE_WINE=true
GNP_WINEPREFIX=/opt/wine/enshrouded
GNP_WINEARCH=win64
GNP_DISPLAY=:99
GNP_XVFB_RESOLUTION=1024x768x16
GNP_WINEDEBUG=-all
```

---

### ⚙️ Exécution

```env
GNP_START_ARGS=
```

---

## 📝 Configuration générée automatiquement

L'image génère `enshrouded_server.json` à chaque démarrage depuis les variables d'environnement :

```json
{
    "name": "GNP Enshrouded Server",
    "password": "",
    "saveDirectory": "./savegame",
    "logDirectory": "./logs",
    "ip": "0.0.0.0",
    "gamePort": 15636,
    "queryPort": 15637,
    "slotCount": 16
}
```

Une copie est disponible dans `/opt/games/config/enshrouded_server.json` pour inspection externe.

---

## 💾 Volumes

```yaml
volumes:
  - ./data/server:/opt/games/server
  - ./data/config:/opt/games/config
  - ./data/wine:/opt/wine
  - ./data/steamcmd:/opt/steamcmd
```

---

## ▶️ Exemple docker-compose

```yaml
services:
  enshrouded:
    image: slymer29/gnp-enshrouded:latest
    container_name: gnp-enshrouded
    restart: unless-stopped
    stop_grace_period: 30s

    ports:
      - "15636:15636/udp"
      - "15637:15637/udp"

    environment:
      GNP_TZ: "Europe/Paris"
      GNP_PUID: "1000"
      GNP_PGID: "1000"

      GNP_STEAM_APP_ID: "2278520"
      GNP_STEAM_USER: "anonymous"
      GNP_STEAM_PASSWORD: ""
      GNP_GAME_UPDATE: "true"
      GNP_VALIDATE_FILES: "false"
      GNP_INSTALL_DIR: "/opt/games/server"

      GNP_SERVER_NAME: "Mon serveur Enshrouded"
      GNP_SERVER_PASSWORD: ""
      GNP_MAX_PLAYERS: "16"

      GNP_GAME_PORT: "15636"
      GNP_QUERY_PORT: "15637"

      GNP_USE_WINE: "true"
      GNP_WINEPREFIX: "/opt/wine/enshrouded"
      GNP_WINEARCH: "win64"
      GNP_DISPLAY: ":99"
      GNP_XVFB_RESOLUTION: "1024x768x16"
      GNP_WINEDEBUG: "-all"

      GNP_START_ARGS: ""

    volumes:
      - ./data/server:/opt/games/server
      - ./data/config:/opt/games/config
      - ./data/wine:/opt/wine
      - ./data/steamcmd:/opt/steamcmd
```

---

## 🧠 Wine / Xvfb

Enshrouded Dedicated Server est une application Windows — Wine et Xvfb sont obligatoires sous Linux.

Xvfb est démarré en premier, puis le script attend jusqu'à 30 secondes que le display soit accessible avant d'initialiser Wine. `wineboot --init` est ignoré si le prefix Wine existe déjà (`system.reg` présent), ce qui accélère les redémarrages.

Pour débugger Wine :

```env
GNP_WINEDEBUG=warn+all
```

Par défaut `GNP_WINEDEBUG=-all` masque les logs très verbeux de Wine pour garder des logs GNP lisibles.

---

## 🔧 Debug

Voir les logs du conteneur :

```bash
docker logs -f gnp-enshrouded
```

Relancer proprement :

```bash
docker restart gnp-enshrouded
docker logs -f gnp-enshrouded
```

---

## ⚠️ Important

- Enshrouded Dedicated Server est une application Windows exécutée via Wine.
- Le premier démarrage peut être long : téléchargement SteamCMD + initialisation Wine.
- L'image ne contient pas les fichiers du jeu — téléchargement automatique au premier lancement.
- La limite officielle est **16 joueurs** — valeurs supérieures ignorées par le jeu.
- `enshrouded_server.json` est **régénéré à chaque démarrage** depuis les variables d'environnement.

---

## 🎯 Intégration GameNodePanel

Cette image suit le standard GNP :

- Variables unifiées (`GNP_*`)
- Structure identique pour tous les jeux
- Déploiement automatisé
- Logs clairs pour le panel
- Gestion centralisée via panel

---

## 🔥 Auteur

Image maintenue par **slymer29**

Optimisée pour l'écosystème **GameNodePanel (GNP)**

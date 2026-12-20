# Smart Environment Monitoring and Ventilation System

**Projet de fin de module — Cloud Computing et Internet des Objets (IoT)**  
Semestre 5 — Informatique appliquée — Année universitaire 2026–2027

## Auteurs

- Aymane Tabibi
- Abderrahim Zedgui

## Présentation

Smart Environment est une plateforme IoT locale de surveillance et de régulation environnementale pour trois salles. Des capteurs virtuels Python génèrent des mesures de température, d’humidité et de concentration en CO₂. Les données transitent par MQTT, sont analysées par Node-RED, visualisées dans un tableau de bord et conservées dans PostgreSQL. Une ventilation virtuelle par salle reçoit des commandes automatiques ou manuelles.

Aucun capteur physique ni compte Cloud payant n’est nécessaire. Les valeurs mesurées sont simulées.

## Fonctionnalités

- Simulation de trois salles avec identifiants, occupation et exposition.
- Publication de mesures JSON horodatées toutes les cinq secondes.
- Communication MQTT bidirectionnelle avec authentification.
- Classification de chaque salle en état normal, attention ou critique.
- Ventilation automatique et forçage manuel indépendant par salle.
- Tableau de bord avec jauges, graphiques temporels et thème CSS clair personnalisé.
- Validation des messages avant traitement et insertion en base.
- Historique des mesures et des changements d’état dans PostgreSQL.
- Authentification distincte de l’éditeur Node-RED et du tableau de bord.
- Image Docker Node-RED personnalisée avec modules et fichiers de configuration intégrés.

## Architecture

```mermaid
flowchart LR
    S["Capteurs simules - Python - 3 salles"];
    M["Mosquitto - Broker MQTT"];
    N["Node-RED - Validation et regulation"];
    P[("PostgreSQL - Historique")];
    D["Dashboard - Supervision et commande"];

    S -->|Mesures JSON| M;
    M -->|Mesures| N;
    N -->|Consignes ON/OFF| M;
    M -->|Commandes| S;
    N -->|INSERT SQL| P;
    N -->|Indicateurs| D;
    D -->|Mode manuel| N;
```

Le prototype utilise quatre services Docker Compose. La validation et le traitement sont réalisés dans Node-RED ; une passerelle Edge indépendante constitue une perspective d’amélioration.

| Service | Technologie | Rôle |
|---|---|---|
| `sensor` | Python 3.12, Paho MQTT | Simulation des capteurs et actionneurs |
| `broker` | Eclipse Mosquitto 2 | Transport MQTT |
| `nodered` | Node-RED et Dashboard | Validation, régulation et supervision |
| `db` | PostgreSQL 16 | Stockage persistant |

## Arborescence

```text
projet_cloud/
├── docker-compose.yaml
├── Dockerfile.nodered
├── .dockerignore
├── .gitignore
├── .env                   # Configuration privée (non suivie par Git)
├── sensors.py
├── flows.json
├── flows_cred.template.json
├── settings.js
├── init.sql
├── mosquitto.conf
└── README.md
```

Le rapport technique et la vidéo de démonstration sont des livrables complémentaires.

## Installation et lancement

### 1. Prérequis

- Docker Desktop avec Docker Compose v2, ou Docker Engine et le plugin Compose.
- PowerShell sous Windows ou un terminal équivalent.
- Git si le projet est obtenu depuis le dépôt.
- Une connexion Internet pour la construction initiale des images.

Extraire l’archive de livraison ou récupérer la branche finale du dépôt, puis ouvrir un terminal à la racine du projet.

### 2. Préparer les fichiers

Le Dockerfile attend un fichier nommé exactement `flows.json`. Si le dernier export porte le nom `flows (2).json`, le renommer avant la construction :

```powershell
Rename-Item "flows (2).json" "flows.json"
```

Après un nouvel export, vérifier que le nœud PostgreSQL utilise le service interne `db`, le nom de base issu de `POSTGRES_DB` et les variables `POSTGRES_USER` et `POSTGRES_PASSWORD`.

### 3. Configurer les variables d’environnement

Créer un fichier privé `.env` à la racine du projet. Exemple de structure (remplacer les valeurs d’exemple) :

```dotenv
MQTT_USER=utilisateur_mqtt
MQTT_PASSWORD=REMPLACER_PAR_UN_MOT_DE_PASSE

POSTGRES_USER=utilisateur_db
POSTGRES_PASSWORD=REMPLACER_PAR_UN_AUTRE_MOT_DE_PASSE
POSTGRES_DB=smartenv

NODE_RED_ADMIN_USER=admin
NODE_RED_ADMIN_HASH='REMPLACER_PAR_UN_HASH_BCRYPT'

NODE_RED_DASHBOARD_USER=user
NODE_RED_DASHBOARD_HASH='REMPLACER_PAR_UN_HASH_BCRYPT'
```

Les mots de passe MQTT et PostgreSQL doivent être distincts et robustes. Pour la configuration actuelle du broker, utiliser des valeurs alphanumériques longues, sans espaces.

Les variables `NODE_RED_ADMIN_HASH` et `NODE_RED_DASHBOARD_HASH` doivent contenir des empreintes bcrypt valides ; conserver les guillemets simples autour des empreintes dans le fichier `.env`.

Pour générer une empreinte bcrypt :

```powershell
docker run --rm -it --entrypoint node-red nodered/node-red:latest admin hash-pw
```

Répéter avec un mot de passe distinct pour le compte de supervision. Les identifiants de démonstration doivent être communiqués au destinataire par un canal privé, et non dans le README.

### 4. Construire et lancer les services

```powershell
docker compose config --quiet
docker compose up -d --build
docker compose ps
```

Le fichier `Dockerfile.nodered` installe notamment :

- `node-red-dashboard@3.6.6`
- `node-red-contrib-postgresql@0.16.2`

Il prépare aussi `flows.json`, `settings.js` et le modèle de credentials pour l’initialisation d’un volume Node-RED neuf.

**Attention :** la reconstruction de l’image ne remplace pas la configuration d’un volume Node-RED déjà rempli. Un test d’installation sur un volume neuf est recommandé avant remise.

### 5. Accéder aux interfaces

| Interface | Adresse |
|---|---|
| Éditeur Node-RED | http://localhost:1880 |
| Dashboard | http://localhost:1880/ui |
| MQTT (depuis l’hôte) | localhost:1883 |
| PostgreSQL (depuis l’hôte) | localhost:5432 |

Entre conteneurs, utiliser les noms de services `broker` pour Mosquitto et `db` pour PostgreSQL, et non `localhost`.

## Communication MQTT

| Topic | Rôle |
|---|---|
| `smartenv/<salle>/mesures` | Mesures JSON de la salle |
| `smartenv/<salle>/ventilation` | Commande ON/OFF |
| `smartenv/status` | Statut en ligne ou hors ligne du simulateur |

Les identifiants de salle sont `salle1`, `salle2` et `salle3`.

### Exemple de mesure JSON

```json
{
  "id": "capteur_salle1",
  "timestamp": "2026-12-20T11:32:31+00:00",
  "occupation": "elevee",
  "exposition": "sud",
  "temperature": 28.0,
  "humidite": 55,
  "co2": 1100,
  "ventilation": "OFF"
}
```

### Observer les mesures et les commandes

Toutes les mesures :

```powershell
docker compose exec broker sh -c 'mosquitto_sub -h localhost -u "$MQTT_USER" -P "$MQTT_PASSWORD" -t "smartenv/+/mesures" -v'
```

Tous les échanges du projet :

```powershell
docker compose exec broker sh -c 'mosquitto_sub -h localhost -u "$MQTT_USER" -P "$MQTT_PASSWORD" -t "smartenv/#" -v'
```

Arrêter un abonnement avec Ctrl+C.

### Commander la ventilation

Désactiver le mode automatique de la salle concernée pour éviter que la prochaine régulation remplace la commande manuelle.

```powershell
docker compose exec broker sh -c 'mosquitto_pub -h localhost -u "$MQTT_USER" -P "$MQTT_PASSWORD" -t "smartenv/salle1/ventilation" -m "ON"'

docker compose exec broker sh -c 'mosquitto_pub -h localhost -u "$MQTT_USER" -P "$MQTT_PASSWORD" -t "smartenv/salle1/ventilation" -m "OFF"'
```

## Règles de régulation

Les niveaux sont évalués dans cet ordre :

| État | Condition |
|---|---|
| Critique | Température ≥ 34 °C ou CO₂ ≥ 1 000 ppm |
| Attention | Température ≥ 26 °C ou CO₂ ≥ 800 ppm |
| Normal | Aucun des seuils précédents atteint |

En mode automatique, la ventilation passe à ON si la température dépasse **26 °C** ou si le CO₂ dépasse **800 ppm**, et à OFF sinon.

La classification inclut l’égalité, contrairement au seuil d’activation. Ainsi, à exactement 800 ppm et 24 °C, la salle est en attention mais la régulation automatique envoie OFF.

En mode manuel, les commandes automatiques sont suspendues pour la salle sélectionnée.

## Validation des messages

Les fonctions JavaScript rejettent les messages JSON invalides, les objets incomplets, les identifiants de salle incohérents, les dates invalides, les valeurs non numériques, une humidité hors de 0 à 100 %, un CO₂ négatif et les états de ventilation différents de ON/OFF.

Une entrée rejetée ne doit pas déclencher de commande ni d’insertion SQL.

Test volontaire avec un objet vide :

```powershell
docker compose exec broker sh -c 'mosquitto_pub -h localhost -u "$MQTT_USER" -P "$MQTT_PASSWORD" -t "smartenv/salle1/mesures" -m "{}"'
docker compose logs --tail 30 nodered
```

## PostgreSQL

Le script `init.sql` initialise les deux tables suivantes :

| Table | Contenu |
|---|---|
| `mesures` | Salle, température, humidité, CO₂, ventilation et date d’insertion |
| `evenements` | Salle, changement d’état et date d’insertion |

Les insertions utilisent des paramètres SQL. Un événement d’état est enregistré au premier relevé, puis lorsque l’état de la salle change.

Connexion à la base :

```powershell
docker compose exec db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"'
```

Dans `psql` :

```sql
-- Lister les tables
\dt

-- Afficher les dix dernières mesures
SELECT * FROM mesures ORDER BY id DESC LIMIT 10;

-- Consulter une salle
SELECT * FROM mesures WHERE salle = 'salle1' ORDER BY id DESC LIMIT 10;

-- Afficher les derniers événements
SELECT * FROM evenements ORDER BY id DESC LIMIT 10;

-- Compter les mesures
SELECT COUNT(*) FROM mesures;

-- Actualiser les dernières mesures toutes les cinq secondes
SELECT * FROM mesures ORDER BY id DESC LIMIT 10;
\watch 5

-- Quitter psql
\q
```

## Sécurité

- Mosquitto refuse les connexions anonymes.
- Les secrets sont injectés par le fichier `.env` local, exclu de Git.
- `settings.js` utilise `adminAuth` pour l’éditeur et `httpNodeAuth` pour le tableau de bord.
- Les mots de passe Node-RED sont représentés par des empreintes bcrypt.
- Le modèle de credentials MQTT contient des références aux variables d’environnement et pas les secrets eux-mêmes.
- Les requêtes PostgreSQL utilisent des paramètres.
- Les mots de passe et leurs empreintes ne doivent apparaître ni dans les captures, ni dans la vidéo publique, ni dans le dépôt Git.

Le projet est prévu pour une démonstration sur un poste local. Une exposition à un réseau externe nécessiterait notamment TLS/HTTPS, des restrictions d’accès aux ports et des ACL MQTT.

## Persistance et arrêt

Les volumes nommés `postgres_data` et `nodered_data` conservent les données et la configuration.

Arrêter les conteneurs en conservant les volumes :

```powershell
docker compose down
```

Redémarrer :

```powershell
docker compose up -d
```

**Ne pas exécuter `docker compose down -v` si les données doivent être conservées.** Cette commande supprime les volumes du projet.

## Démonstration

1. Lancer la plateforme et vérifier les quatre services avec `docker compose ps`.
2. Ouvrir l’éditeur Node-RED et le tableau de bord protégé.
3. Présenter les jauges et les courbes des trois salles.
4. Observer les états normal, attention et critique.
5. Montrer le fonctionnement automatique puis la commande manuelle.
6. Observer les sujets MQTT et le retour des mesures.
7. Tester un message invalide et vérifier son rejet.
8. Consulter les mesures et événements enregistrés dans PostgreSQL.
9. Arrêter les services sans supprimer les volumes.

## Dépannage

```powershell
docker compose ps
docker compose logs --tail 80 broker sensor nodered db
```

| Problème | Vérifications |
|---|---|
| Construction impossible | Nom exact `flows.json`, présence de `settings.js` et `flows_cred.template.json`. |
| Pas de mesures MQTT | Broker démarré, identifiants dans `.env`, sujets et logs du simulateur. |
| Dashboard vide | Flux déployé, connexion MQTT, modules Dashboard installés et logs Node-RED. |
| PostgreSQL inaccessible | Santé du service `db`, variables de connexion et configuration du nœud PostgreSQL. |
| Modifications absentes | Exporter et reconstruire l’image ; un volume existant ne se met pas automatiquement à jour. |
| Authentification impossible | Vérifier les empreintes bcrypt, les guillemets simples de `.env` et les paramètres du volume Node-RED actif. |

Après modification des fichiers de construction :

```powershell
docker compose build nodered
```

## État de validation et perspectives

Le prototype a été démontré dans l’environnement local du projet. Les trois fonctions Node-RED du dernier export ont réussi 39 vérifications de logique exécutées isolément (13 scénarios par salle). La construction de l’image personnalisée a été réalisée, mais le démarrage intégral sur des volumes vierges reste à vérifier.

Perspectives :

- Passerelle Edge autonome entre le simulateur et la plateforme.
- Distinction complète entre consigne demandée et état réel de la ventilation.
- Hystérésis pour réduire les changements fréquents autour des seuils.
- Conservation de l’horodatage source dans la base.
- Chiffrement TLS et contrôle d’accès par topic.

## Licence

<<<<<<< HEAD
Projet pédagogique. Aucune licence de redistribution publique n’a été spécifiée pour le moment.

=======
Projet pédagogique. Aucune licence de redistribution publique n’a été spécifiée.
>>>>>>> 3thbranch

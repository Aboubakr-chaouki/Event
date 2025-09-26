# Events App - Plateforme de Gestion d'Événements

Application de découverte et création d'événements avec backend Go/Fiber et frontend React/TypeScript.

## Stack Technique
- **Backend** : Go + Fiber + GORM + MySQL
- **Frontend** : React + TypeScript + Tailwind CSS
- **DevOps** : Docker + Docker Compose
- **Base de données** : MySQL 8.0 + phpMyAdmin

## Installation avec Docker

### Prérequis
- Docker et Docker Compose installés

### Démarrage rapide

```bash
# 1. Cloner le projet
git clone <url-du-repo>
cd events-app

# 2. Configurer l'environnement backend
cp server/.env.example server/.env
# Éditer server/.env avec tes valeurs (voir section Configuration)

# 3. Lancer l'application
docker-compose up --build

# 4. Accéder aux services
# Frontend: http://localhost:5173
# Backend API: http://localhost:4242  
# phpMyAdmin: http://localhost:8081 (root/root)
```

### Commandes Docker utiles

```bash
# Arrêter l'application
docker-compose down

# Reset complet (supprime les données)
docker-compose down -v

# Voir les logs
docker-compose logs -f

# Rebuild après modifications
docker-compose up --build
```

## Configuration

### Fichier server/.env

```env
# Environment
ENV=development
JWT_SECRET=your_jwt_secret_key_here_make_it_long_and_complex

# Database (pour Docker, garder ces valeurs)
DB_USER=root
DB_PASSWORD=root
DB_HOST=db
DB_PORT=3306
DB_NAME=my_event

# Google OAuth (optionnel)
GOOGLE_CLIENT_ID=your_google_client_id.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=your_google_client_secret
GOOGLE_REDIRECT_URL=http://localhost:4242/api/auth/google/callback

# Frontend URL
FRONTEND_URL=http://localhost:5173
```

### Configuration Google OAuth (optionnel)

1. Aller sur [Google Cloud Console](https://console.cloud.google.com/)
2. Créer un nouveau projet ou sélectionner un existant
3. Activer l'API Google+
4. Créer des identifiants OAuth 2.0 :
    - Type : Application Web
    - Origines autorisées : `http://localhost:5173`
    - URI de redirection : `http://localhost:4242/api/auth/google/callback`
5. Copier Client ID et Client Secret dans le `.env`

## Base de données

### Tables créées automatiquement
- `users` - Utilisateurs de l'application
- `sorties` - Événements/sorties créés par les utilisateurs
- `sortie_participants` - Participants aux sorties
- `messages` - Messages dans les sorties
- `point_of_interests` - Points d'intérêt
- `sortie_points_of_interest` - Association sorties/points d'intérêt

### Données de test
Le script `init.sql` crée automatiquement :
- 3 utilisateurs de test (Admin, TestUser, Demo)
- 3 sorties d'exemple
- Messages et points d'intérêt associés

### Accès phpMyAdmin
- URL : http://localhost:8081
- Utilisateur : `root`
- Mot de passe : `root`

## API Endpoints

### Authentification
```
POST /api/auth/register     # Inscription
POST /api/auth/login        # Connexion  
GET  /api/auth/google       # OAuth Google
```

### Sorties
```
GET    /api/sorties                 # Toutes les sorties
POST   /api/sorties                 # Créer une sortie
GET    /api/sorties/:id             # Détails sortie
DELETE /api/sorties/:id             # Supprimer sortie
GET    /api/sorties/me/:userId      # Sorties créées par utilisateur
GET    /api/sorties/user/:userId    # Sorties où l'utilisateur participe
```

### Participants
```
POST   /api/add_participant/:sortieId/:userId    # Rejoindre
DELETE /api/remove_participant/:sortieId/:userId # Quitter
```

## Fonctionnalités

### Utilisateurs
- Inscription/connexion (email + OAuth Google)
- Profils avec avatar et description
- Gestion des sorties créées et participations

### Événements
- Découverte d'événements publics (API OpenDataSoft)
- Recherche par ville et mots-clés
- Pagination et filtres
- Géolocalisation avec cartes interactives

### Sorties
- Création de sorties basées sur des événements publics
- Visibilité publique/privée
- Système de participants
- Messagerie intégrée par sortie
- Points d'intérêt géographiques

## Débogage

### Erreurs communes

**Backend ne démarre pas :**
```bash
# Vérifier les logs
docker-compose logs backend

# Problèmes DB courants
docker-compose logs db
```

**Frontend ne charge pas :**
```bash  
# Vérifier que le backend répond
curl http://localhost:4242/api/sorties

# Logs frontend
docker-compose logs frontend
```

**Base de données vide :**
- Vérifier que `init.sql` existe à la racine
- Consulter les logs MySQL
- Utiliser phpMyAdmin pour inspecter les tables

### Reset complet
```bash
docker-compose down -v
docker-compose up --build
```

## Installation locale (sans Docker)

### Prérequis
- Go 1.21+, Node.js 18+, MySQL 8.0+

### Backend
```bash
cd server
cp .env.example .env
# Éditer .env avec tes configs MySQL locales
go mod download  
go run main.go
```

### Frontend
```bash
cd my_event_front
npm install
npm run dev
```

## Contribution

1. Fork le projet
2. Créer une branche (`git checkout -b feature/ma-feature`)
3. Commit (`git commit -m 'Ajout nouvelle feature'`)
4. Push (`git push origin feature/ma-feature`)
5. Ouvrir une Pull Request

## Support

- Consulter les logs Docker en cas de problème
- Vérifier la configuration des variables d'environnement
- Utiliser phpMyAdmin pour inspecter la base de données
# GoodLight App - Backend

Backend FastAPI pour l'application GoodLight avec MongoDB Atlas.

## 🚀 Fonctionnalités

- ✅ Authentification TOTP avec Google Authenticator
- ✅ Base de données MongoDB Atlas (NoSQL)
- ✅ Upload de médias vers Cloudinary
- ✅ Messagerie en temps réel
- ✅ Gestion des utilisateurs avec droits admin
- ✅ Détection automatique de port disponible
- ✅ API REST complète

## 📋 Prérequis

- Python 3.8+
- Compte MongoDB Atlas
- Compte Cloudinary (pour les médias)

## ⚙️ Installation

1. **Cloner le repository :**
```bash
git clone https://github.com/BelikanM/CARTABON1.git
cd CARTABON1/backend_py
```

2. **Installer les dépendances :**
```bash
pip install -r requirements.txt
```

3. **Configurer les variables d'environnement :**
Créer un fichier `.env` avec vos credentials :

```env
# MongoDB Atlas
MONGO_URI=mongodb+srv://votre-user:votre-password@cluster.mongodb.net/votre-db

# JWT Secrets
JWT_SECRET=votre-secret-jwt
JWT_REFRESH_SECRET=votre-refresh-secret

# Cloudinary (optionnel pour les médias)
CLOUDINARY_CLOUD_NAME=votre-cloud-name
CLOUDINARY_API_KEY=votre-api-key
CLOUDINARY_API_SECRET=votre-api-secret
```

## 🗄️ Base de données MongoDB

L'application utilise MongoDB Atlas avec les collections suivantes :

- `users` : Utilisateurs de l'application
- `messages` : Messages de chat
- `posts` : Publications avec médias
- `notes` : Notes personnelles

### Utilisateur Admin

Un utilisateur admin est automatiquement créé :
- **Téléphone** : +241076356144
- **Nom** : Admin Principal
- **Rôles** : Accès complet à toutes les données

## 🚀 Lancement du serveur

```bash
python main.py
```

Le serveur détecte automatiquement un port disponible (commençant par 5000) et affiche l'URL complète.

## 📡 API Endpoints

### Authentification
- `POST /register` - Inscription utilisateur
- `POST /send-otp` - Envoi QR code Google Authenticator
- `POST /verify-otp` - Vérification OTP

### Utilisateurs
- `GET /users` - Liste des utilisateurs
- `GET /users/{id}` - Détails utilisateur

### Messagerie
- `GET /messages/{room}` - Messages d'une salle
- `POST /messages` - Envoyer un message

### Publications
- `GET /posts` - Liste des posts
- `POST /posts` - Créer un post avec médias

### Notes
- `GET /notes/{user_id}` - Notes d'un utilisateur
- `POST /notes` - Créer une note

### Système
- `GET /` - Statut de l'API
- `GET /ip` - Informations de connexion (IP, port, URL complète)

## 🔧 Configuration avancée

### Variables d'environnement

| Variable | Description | Défaut |
|----------|-------------|---------|
| `MONGO_URI` | URI de connexion MongoDB Atlas | - |
| `JWT_SECRET` | Secret pour les tokens JWT | - |
| `PORT` | Port du serveur | 5000 (auto) |

### Cloudinary (pour les médias)

```python
cloudinary.config(
    cloud_name='votre-cloud-name',
    api_key='votre-api-key',
    api_secret='votre-api-secret'
)
```

## 🌐 Déploiement

L'application est prête pour le déploiement sur :

- **Heroku**
- **Railway**
- **Vercel**
- **Docker**
- **Serveur dédié**

### Variables d'environnement pour la production

Assurez-vous de définir toutes les variables d'environnement sensibles en production.

## 📱 Application Frontend

L'application Flutter associée se trouve dans le répertoire parent `good_light_app/`.

## 🤝 Contribution

1. Fork le projet
2. Créer une branche feature (`git checkout -b feature/AmazingFeature`)
3. Commit vos changements (`git commit -m 'Add some AmazingFeature'`)
4. Push vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrir une Pull Request

## 📄 Licence

Ce projet est sous licence MIT.
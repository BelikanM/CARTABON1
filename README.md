# GoodLight - Application Sociale

Une application sociale moderne développée avec Flutter (frontend) et FastAPI (backend), utilisant MongoDB Atlas pour la persistance des données.

## 🏗️ Architecture

### Frontend (Flutter)
- Interface utilisateur moderne et responsive
- Authentification avec Google Authenticator (TOTP)
- Gestion des utilisateurs, messages, posts et notes
- Upload de médias via Cloudinary

### Backend (Python/FastAPI)
- API RESTful avec documentation automatique
- Base de données MongoDB Atlas (NoSQL)
- Authentification JWT + TOTP
- Gestion automatique des ports
- Déploiement cloud-ready

## 🚀 Démarrage Rapide

### Prérequis
- Flutter SDK (3.0+)
- Python 3.8+
- MongoDB Atlas account
- Git

### Installation

1. **Cloner le repository**
   ```bash
   git clone https://github.com/BelikanM/CARTABON1.git
   cd good_light_app
   ```

2. **Backend Setup**
   ```bash
   cd backend_py

   # Installer les dépendances
   pip install -r requirements.txt

   # Configurer l'environnement
   cp .env.example .env
   # Éditer .env avec vos credentials MongoDB
   ```

3. **Frontend Setup**
   ```bash
   # Depuis la racine du projet
   flutter pub get
   flutter run
   ```

## 🔧 Configuration

### Variables d'Environnement (.env)
```env
# MongoDB Atlas
MONGO_URI=mongodb+srv://username:password@cluster.mongodb.net/dbname

# JWT Secrets
JWT_SECRET=votre-secret-jwt
JWT_REFRESH_SECRET=votre-refresh-secret

# Cloudinary (optionnel)
CLOUDINARY_CLOUD_NAME=votre-cloud-name
CLOUDINARY_API_KEY=votre-api-key
CLOUDINARY_API_SECRET=votre-api-secret
```

## 📱 Fonctionnalités

### Authentification
- ✅ Inscription/Connexion utilisateur
- ✅ Authentification TOTP (Google Authenticator)
- ✅ Gestion des sessions JWT

### Réseau Social
- ✅ Profils utilisateurs
- ✅ Messages privés
- ✅ Publications (posts)
- ✅ Notes personnelles
- ✅ Échanges communautaires

### Médias
- ✅ Upload d'images
- ✅ Intégration Cloudinary
- ✅ Gestion des médias

## 🌐 API Endpoints

### Utilisateurs
- `POST /register` - Inscription
- `POST /login` - Connexion
- `GET /users` - Liste des utilisateurs
- `GET /users/{id}` - Détails utilisateur

### Messages
- `GET /messages` - Messages reçus
- `POST /messages` - Envoyer un message
- `DELETE /messages/{id}` - Supprimer un message

### Posts
- `GET /posts` - Liste des posts
- `POST /posts` - Créer un post
- `PUT /posts/{id}` - Modifier un post
- `DELETE /posts/{id}` - Supprimer un post

### Notes
- `GET /notes` - Notes personnelles
- `POST /notes` - Créer une note
- `PUT /notes/{id}` - Modifier une note
- `DELETE /notes/{id}` - Supprimer une note

## 🐳 Déploiement Docker

### Développement Local
```bash
cd backend_py
docker-compose up --build
```

### Production
```bash
# Build et déploiement
docker build -t goodlight-backend .
docker run -p 8000:8000 --env-file .env goodlight-backend
```

## ☁️ Déploiement Cloud

### Heroku
```bash
heroku create goodlight-backend
heroku config:set $(cat .env | xargs)
git push heroku main
```

### Railway/Vercel
1. Connecter le repo GitHub
2. Définir les variables d'environnement
3. Déployer automatiquement

## 🧪 Tests

```bash
# Backend tests
cd backend_py
python -m pytest

# Flutter tests
flutter test
```

## 📊 Monitoring

- Endpoint santé : `GET /`
- Logs détaillés au démarrage
- Validation de connexion MongoDB

## 🔒 Sécurité

- Authentification multi-facteurs (TOTP)
- Tokens JWT avec expiration
- Validation des entrées
- Connexion sécurisée MongoDB Atlas

## 🤝 Contribution

1. Fork le projet
2. Créer une branche feature (`git checkout -b feature/AmazingFeature`)
3. Commit les changements (`git commit -m 'Add some AmazingFeature'`)
4. Push vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrir une Pull Request

## 📝 License

Ce projet est sous licence MIT - voir le fichier [LICENSE](LICENSE) pour plus de détails.

## 📞 Support

Pour toute question ou problème :
- Ouvrir une issue sur GitHub
- Contacter l'équipe de développement

---

**Développé avec ❤️ par l'équipe GoodLight**

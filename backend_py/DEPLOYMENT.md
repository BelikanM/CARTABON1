# GoodLight Backend - Déploiement

## 🚀 Déploiement Rapide

### 1. Prérequis
- Python 3.8+
- Compte MongoDB Atlas
- Git

### 2. Installation
```bash
# Cloner le repository
git clone https://github.com/BelikanM/CARTABON1.git
cd CARTABON1/backend_py

# Installer les dépendances
pip install -r requirements.txt
```

### 3. Configuration
Créer un fichier `.env` :
```env
MONGO_URI=mongodb+srv://SETRAF:Dieu19961991%3F%3F%21%3F%3F%21@cluster0.5tjz9v0.mongodb.net/myDatabase2?retryWrites=true&w=majority&appName=Cluster0
JWT_SECRET=Dieu19961991??!??!
JWT_REFRESH_SECRET=Dieu19961991??!??!_refresh
```

### 4. Lancement
```bash
python main.py
```

## 🌐 Déploiement en Production

### Heroku
```bash
# Créer l'app Heroku
heroku create goodlight-backend

# Définir les variables d'environnement
heroku config:set MONGO_URI="votre-mongo-uri"
heroku config:set JWT_SECRET="votre-jwt-secret"

# Déployer
git push heroku main
```

### Railway
1. Connecter votre repo GitHub
2. Définir les variables d'environnement dans le dashboard
3. Railway détecte automatiquement l'app Python

### Vercel
```bash
# Installer Vercel CLI
npm i -g vercel

# Déployer
vercel --prod
```

## 🔧 Variables d'Environnement Requises

| Variable | Description | Exemple |
|----------|-------------|---------|
| `MONGO_URI` | URI MongoDB Atlas | `mongodb+srv://...` |
| `JWT_SECRET` | Secret JWT | `votre-secret-ici` |
| `JWT_REFRESH_SECRET` | Secret refresh JWT | `votre-refresh-secret` |

## 📊 Monitoring

L'API inclut un endpoint de santé :
```bash
GET / - Vérifier le statut de l'API
GET /ip - Informations de connexion
```

## 🔒 Sécurité

- ✅ Authentification TOTP (Google Authenticator)
- ✅ Tokens JWT pour l'autorisation
- ✅ Connexion sécurisée à MongoDB Atlas
- ✅ Variables d'environnement pour les secrets

## 📈 Performance

- ✅ Base de données NoSQL (MongoDB)
- ✅ Détection automatique de port
- ✅ Connexion persistante à la DB
- ✅ Optimisé pour le cloud
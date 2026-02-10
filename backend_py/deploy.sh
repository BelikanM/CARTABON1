#!/bin/bash

# Script de déploiement GoodLight Backend
# Utilisation: ./deploy.sh

echo "🚀 Déploiement GoodLight Backend"

# Vérifier si .env existe
if [ ! -f .env ]; then
    echo "❌ Fichier .env manquant. Copiez .env.example vers .env et configurez-le."
    exit 1
fi

# Installer les dépendances
echo "📦 Installation des dépendances..."
pip install -r requirements.txt

# Tester la connexion MongoDB
echo "🗄️ Test de connexion MongoDB..."
python -c "
import os
from dotenv import load_dotenv
from pymongo import MongoClient

load_dotenv()
uri = os.getenv('MONGO_URI')
if not uri:
    print('❌ MONGO_URI manquante dans .env')
    exit(1)

try:
    client = MongoClient(uri, serverSelectionTimeoutMS=5000)
    client.admin.command('ping')
    print('✅ Connexion MongoDB réussie')
except Exception as e:
    print(f'❌ Erreur de connexion MongoDB: {e}')
    exit(1)
"

# Lancer le serveur
echo "🌐 Démarrage du serveur..."
python main.py
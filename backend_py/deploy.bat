@echo off
REM Script de déploiement GoodLight Backend (Windows)
REM Utilisation: deploy.bat

echo 🚀 Déploiement GoodLight Backend

REM Vérifier si .env existe
if not exist .env (
    echo ❌ Fichier .env manquant. Copiez .env.example vers .env et configurez-le.
    pause
    exit /b 1
)

REM Installer les dépendances
echo 📦 Installation des dépendances...
pip install -r requirements.txt

REM Tester la connexion MongoDB
echo 🗄️ Test de connexion MongoDB...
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
    print('❌ Erreur de connexion MongoDB: ' + str(e))
    exit(1)
"

REM Lancer le serveur
echo 🌐 Démarrage du serveur...
python main.py

pause
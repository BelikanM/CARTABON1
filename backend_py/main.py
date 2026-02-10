from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware
import os
import json
from datetime import datetime
import cloudinary
import cloudinary.uploader
import pyotp
import socket
import uvicorn
from pydantic import BaseModel
from pymongo import MongoClient
from dotenv import load_dotenv
from bson import ObjectId
from typing import Optional

# Charger les variables d'environnement
load_dotenv()

# Configuration MongoDB
MONGO_URI = os.getenv('MONGO_URI')
MONGO_DB_NAME = os.getenv('MONGO_DB_NAME')

# Connexion à MongoDB
client = MongoClient(MONGO_URI)
db = client[MONGO_DB_NAME]

# Collections
users_collection = db.users
messages_collection = db.messages
posts_collection = db.posts
notes_collection = db.notes

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Cloudinary config
cloudinary.config(
    cloud_name='dddkmikpf',
    api_key='848997274359864',
    api_secret='5TZZdDTf7gmAFk_eVpJWeKgilb8'
)

# Initialisation de la base de données MongoDB
def init_database():
    try:
        # Tester la connexion à MongoDB
        client.admin.command('ping')
        print("✅ Connexion à MongoDB Atlas établie avec succès !")

        # Créer l'utilisateur admin s'il n'existe pas
        admin_user = users_collection.find_one({"phone": "+241076356144"})
        if not admin_user:
            users_collection.insert_one({
                "name": "Admin",
                "surname": "Principal",
                "phone": "+241076356144",
                "photo_url": "",
                "birth_date": None,
                "cell": "",
                "address": "",
                "status": "",
                "created_at": datetime.utcnow(),
                "is_admin": True
            })
            print("✅ Utilisateur admin créé : +241076356144")
        else:
            print("✅ Utilisateur admin déjà existant")

        print("✅ Base de données MongoDB initialisée avec succès !")

    except Exception as e:
        print(f"❌ Erreur de connexion à MongoDB : {e}")
        print("Vérifiez votre connexion internet et les credentials dans le fichier .env")
        exit(1)

# Initialize database on startup
init_database()

# OTP store
otp_store = {}

def get_local_ip():
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.connect(("8.8.8.8", 80))
        ip = s.getsockname()[0]
    except:
        ip = "localhost"
    finally:
        s.close()
    return ip

class RegisterData(BaseModel):
    name: str
    surname: str
    phone: str
    photo_url: str = ""
    birth_date: str
    cell: str
    address: str
    status: str

class SendOTPData(BaseModel):
    phone: str

class VerifyOTPData(BaseModel):
    phone: str
    otp: str

class MessageData(BaseModel):
    text: str
    sender_id: str
    room: str = "general"

class NoteData(BaseModel):
    title: str
    content: str
    user_id: str

@app.get("/")
async def root():
    return {"message": "GOOD LIGHT API fonctionne ✅"}

@app.get("/ip")
async def get_ip():
    port = find_available_port(5000)
    return {
        "ip": get_local_ip(),
        "port": port,
        "full_url": f"http://{get_local_ip()}:{port}"
    }

def find_available_port(start_port=5000, max_attempts=100):
    """Trouve un port disponible en commençant par start_port"""
    import socket
    for port in range(start_port, start_port + max_attempts):
        try:
            with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
                s.bind(('', port))
                return port
        except OSError:
            continue
    raise RuntimeError(f"Aucun port disponible trouvé entre {start_port} et {start_port + max_attempts}")

@app.post("/register")
async def register(data: RegisterData):
    # Vérifier si l'utilisateur existe déjà
    existing_user = users_collection.find_one({"phone": data.phone})
    if existing_user:
        raise HTTPException(status_code=400, detail="Téléphone déjà utilisé")

    # Créer le nouvel utilisateur
    user_doc = {
        "name": data.name,
        "surname": data.surname,
        "phone": data.phone,
        "photo_url": data.photo_url,
        "birth_date": data.birth_date if data.birth_date else None,
        "cell": data.cell,
        "address": data.address,
        "status": data.status,
        "created_at": datetime.utcnow(),
        "is_admin": False
    }

    result = users_collection.insert_one(user_doc)
    user_doc["_id"] = str(result.inserted_id)

    return {"user": {
        "id": str(result.inserted_id),
        "name": data.name,
        "surname": data.surname,
        "phone": data.phone,
        "photo_url": data.photo_url,
        "birth_date": data.birth_date,
        "cell": data.cell,
        "address": data.address,
        "status": data.status
    }}

@app.post("/send-otp")
async def send_otp(data: SendOTPData):
    secret = pyotp.random_base32()
    otp_store[data.phone] = secret

    # Générer l'URL pour le QR code Google Authenticator
    totp = pyotp.TOTP(secret)
    qr_url = totp.provisioning_uri(name=data.phone, issuer_name="GoodLight App")

    return {
        "secret": secret,
        "qr_url": qr_url,
        "message": "Scannez le QR code avec Google Authenticator"
    }

@app.post("/verify-otp")
async def verify_otp(data: VerifyOTPData):
    secret = otp_store.get(data.phone)
    if not secret:
        raise HTTPException(status_code=400, detail="Secret non trouvé, veuillez d'abord envoyer OTP")

    totp = pyotp.TOTP(secret)
    if totp.verify(data.otp):
        user = users_collection.find_one({"phone": data.phone})
        if user:
            del otp_store[data.phone]
            return {"user": {
                "id": str(user["_id"]),
                "name": user["name"],
                "surname": user["surname"],
                "phone": user["phone"],
                "photo_url": user["photo_url"],
                "birth_date": str(user["birth_date"]) if user["birth_date"] else None,
                "cell": user["cell"],
                "address": user["address"],
                "status": user["status"],
                "is_admin": user.get("is_admin", False)
            }}
        else:
            raise HTTPException(status_code=400, detail="User not registered")
    else:
        raise HTTPException(status_code=400, detail="OTP invalide")

@app.get("/messages/{room}")
async def get_messages(room: str):
    # Récupérer les messages avec les informations de l'expéditeur
    messages = list(messages_collection.aggregate([
        {
            "$match": {"room": room}
        },
        {
            "$lookup": {
                "from": "users",
                "localField": "sender_id",
                "foreignField": "_id",
                "as": "sender_info"
            }
        },
        {
            "$unwind": "$sender_info"
        },
        {
            "$sort": {"created_at": 1}
        }
    ]))

    return [{
        "id": str(msg["_id"]),
        "text": msg["text"],
        "sender": {
            "id": str(msg["sender_id"]),
            "name": msg["sender_info"]["name"],
            "surname": msg["sender_info"]["surname"]
        },
        "room": msg["room"],
        "created_at": str(msg["created_at"])
    } for msg in messages]

@app.post("/messages")
async def send_message(data: MessageData):
    message_doc = {
        "text": data.text,
        "sender_id": ObjectId(data.sender_id),
        "room": data.room,
        "created_at": datetime.utcnow()
    }

    result = messages_collection.insert_one(message_doc)
    return {
        "id": str(result.inserted_id),
        "text": data.text,
        "sender_id": data.sender_id,
        "room": data.room
    }

@app.get("/posts")
async def get_posts():
    # Récupérer les posts avec les informations de l'auteur
    posts = list(posts_collection.aggregate([
        {
            "$lookup": {
                "from": "users",
                "localField": "author_id",
                "foreignField": "_id",
                "as": "author_info"
            }
        },
        {
            "$unwind": "$author_info"
        },
        {
            "$sort": {"created_at": -1}
        }
    ]))

    return [{
        "id": str(post["_id"]),
        "title": post["title"],
        "content": post["content"],
        "media": post.get("media", []),
        "author": {
            "id": str(post["author_id"]),
            "name": post["author_info"]["name"],
            "surname": post["author_info"]["surname"]
        },
        "created_at": str(post["created_at"])
    } for post in posts]

@app.post("/posts")
async def create_post(title: str, content: str, author_id: str, media: list[UploadFile] = None):
    media_urls = []
    if media:
        for file in media:
            result = cloudinary.uploader.upload(file.file)
            media_urls.append(result['secure_url'])

    post_doc = {
        "title": title,
        "content": content,
        "media": media_urls,
        "author_id": ObjectId(author_id),
        "created_at": datetime.utcnow()
    }

    result = posts_collection.insert_one(post_doc)
    return {
        "id": str(result.inserted_id),
        "title": title,
        "content": content,
        "media": media_urls
    }

@app.get("/notes/{user_id}")
async def get_notes(user_id: str):
    notes = list(notes_collection.find(
        {"user_id": ObjectId(user_id)}
    ).sort("created_at", -1))

    return [{
        "id": str(note["_id"]),
        "title": note["title"],
        "content": note["content"],
        "user_id": str(note["user_id"]),
        "created_at": str(note["created_at"])
    } for note in notes]

@app.post("/notes")
async def create_note(data: NoteData):
    note_doc = {
        "title": data.title,
        "content": data.content,
        "user_id": ObjectId(data.user_id),
        "created_at": datetime.utcnow()
    }

    result = notes_collection.insert_one(note_doc)
    return {
        "id": str(result.inserted_id),
        "title": data.title,
        "content": data.content
    }

def find_available_port(start_port=5000, max_attempts=100):
    """Trouve un port disponible en commençant par start_port"""
    import socket
    for port in range(start_port, start_port + max_attempts):
        try:
            with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
                s.bind(('', port))
                return port
        except OSError:
            continue
    raise RuntimeError(f"Aucun port disponible trouvé entre {start_port} et {start_port + max_attempts}")

if __name__ == "__main__":
    ip = get_local_ip()
    port = find_available_port(5000)
    print("🚀" + "="*50)
    print("           GOOD LIGHT APP - BACKEND")
    print("="*50)
    print(f"🌐 Serveur démarré sur http://{ip}:{port}")
    print(f"📡 URL API complète: http://{ip}:{port}")
    print(f"🔗 Endpoint de découverte: http://{ip}:{port}/ip")
    print(f"📱 Utilisez cette URL dans votre application Flutter")
    print(f"🗄️ Base de données: MongoDB Atlas")
    print(f"👑 Admin: +241076356144 (Admin Principal)")
    print("="*50)
    print("Appuyez sur Ctrl+C pour arrêter le serveur")
    print("="*50)
    uvicorn.run(app, host="0.0.0.0", port=port)
# 🚀 INSTRUCTIONS DE LANCEMENT - DOMOTICS ACCESS

## ⚠️ ACTION REQUISE AVANT DE LANCER

### ÉTAPE OBLIGATOIRE : Configurer le mot de passe MySQL

Le fichier `backend/.env` a été créé mais vous **DEVEZ** remplacer `VOTRE_MOT_DE_PASSE_MYSQL` par votre vrai mot de passe MySQL.

```powershell
# Ouvrir le fichier .env
cd C:\Users\diogo\Documents\BACHELOR\Domotics-Acces\backend
notepad .env
```

Dans le fichier `.env`, remplacez cette ligne :
```
DB_URL=mysql+asyncmy://root:VOTRE_MOT_DE_PASSE_MYSQL@127.0.0.1:3306/move_acces
```

Par (remplacez `votre_vrai_mdp` par votre mot de passe MySQL) :
```
DB_URL=mysql+asyncmy://root:votre_vrai_mdp@127.0.0.1:3306/move_acces
```

**Sauvegardez et fermez le fichier.**

---

## ✅ CORRECTIONS APPLIQUÉES

J'ai corrigé tous les problèmes suivants :

### 1. **Conflit d'imports `app.db`**
   - ❌ Il y avait un fichier `app/db.py` ET un dossier `app/db/`
   - ✅ Déplacé le contenu dans `app/db/__init__.py`
   - ✅ Supprimé `app/db.py` et les fichiers obsolètes

### 2. **Architecture mixte**
   - ❌ Deux architectures coexistaient (sync dans `app/api/` + async dans `app/routers/`)
   - ✅ Supprimé `app/api/` et `app/core/` (ancienne architecture sync)
   - ✅ Gardé uniquement `app/routers/` (nouvelle architecture async)

### 3. **Fichier .env manquant**
   - ❌ Le fichier `.env` n'existait pas
   - ✅ Créé `backend/.env` avec configuration de base
   - ⚠️ **VOUS DEVEZ** modifier le mot de passe MySQL (voir ci-dessus)

### 4. **Dépendances Python**
   - ✅ Déjà installées : `asyncmy`, `redis`, `prometheus-fastapi-instrumentator`

---

## 🎯 COMMANDES POWERSHELL À LANCER

### TERMINAL 1 - Backend

```powershell
# 1. Naviguer vers backend
cd C:\Users\diogo\Documents\BACHELOR\Domotics-Acces\backend

# 2. Activer l'environnement virtuel
.\venv\Scripts\Activate.ps1

# 3. Vérifier Redis
redis-cli ping
# Doit répondre : PONG

# 4. Vérifier MySQL
Get-Service MySQL*
# Doit être "Running"

# 5. ⚠️ IMPORTANT : Modifier .env avec votre mot de passe MySQL
notepad .env
# Remplacer VOTRE_MOT_DE_PASSE_MYSQL par votre vrai mot de passe
# Sauvegarder et fermer

# 6. Importer les données de test (si pas déjà fait)
Get-Content seed.sql | & "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root -p move_acces

# 7. Lancer le serveur
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

**✅ SUCCÈS attendu :**
```
INFO:     Starting Move Acces API...
INFO:     Redis connection established
INFO:     Prometheus metrics enabled at /metrics
INFO:     Application startup complete.
INFO:     Uvicorn running on http://0.0.0.0:8000
```

**🔗 Tester :** http://localhost:8000/docs

---

### TERMINAL 2 - Flutter

Ouvrir un **NOUVEAU terminal PowerShell** :

```powershell
# 1. Naviguer vers app
cd C:\Users\diogo\Documents\BACHELOR\Domotics-Acces\app

# 2. Installer les dépendances Flutter (si pas déjà fait)
flutter pub get

# 3. Lancer l'app

# Pour émulateur Android :
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000

# Pour device physique (remplacer par votre IP) :
flutter run --dart-define=API_BASE_URL=http://VOTRE_IP:8000
```

---

## 🧪 TESTER L'APPLICATION

**Identifiants de test :**
- Email : `test@example.com`
- Mot de passe : `admin`

**Scénario :**
1. ✅ Login → Dashboard affiche "Bienvenue, Alice Dupont"
2. ✅ Tirer vers le bas → Refresh
3. ✅ Se déconnecter → Retour au login

---

## 🐛 DÉPANNAGE

### ❌ Erreur : "Can't connect to MySQL"

**Solution :**
```powershell
# Vérifier que MySQL tourne
Get-Service MySQL*

# Si "Stopped" :
Start-Service MySQL80

# Tester la connexion
& "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root -p
# Entrer votre mot de passe MySQL
# Si ça marche, c'est le bon mot de passe à mettre dans .env
```

### ❌ Erreur : "Redis connection failed"

**Solution :**
```powershell
# Vérifier que Redis tourne
Get-Service Redis

# Si "Stopped" :
Start-Service Redis

# Tester
redis-cli ping
# Doit répondre : PONG
```

### ❌ Erreur : "error parsing value for field app_secret"

**Solution :**
Le fichier `.env` est manquant ou mal formaté. Recréez-le :

```powershell
cd C:\Users\diogo\Documents\BACHELOR\Domotics-Acces\backend
notepad .env
```

Copiez-collez :
```
DB_URL=mysql+asyncmy://root:VOTRE_MOT_DE_PASSE@127.0.0.1:3306/move_acces
REDIS_URL=redis://localhost:6379/0
APP_SECRET=dev_secret_key_for_local_development_change_in_production_min_32_chars
ENVIRONMENT=development
```

Remplacez `VOTRE_MOT_DE_PASSE` et sauvegardez.

---

## 📋 CHECKLIST FINALE

Avant de lancer, vérifiez :
- [ ] Redis installé et démarré (`redis-cli ping`)
- [ ] MySQL démarré (`Get-Service MySQL*`)
- [ ] Base de données `move_acces` existe
- [ ] Tables créées (users, acces_app, etc.)
- [ ] Fichier `backend/.env` existe
- [ ] **Mot de passe MySQL modifié dans .env**
- [ ] Données de test importées (`seed.sql`)
- [ ] Dépendances Python installées
- [ ] Dépendances Flutter installées

---

**Tout est prêt ! Lancez les commandes ci-dessus. 🚀**

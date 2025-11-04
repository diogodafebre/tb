# 🚀 GUIDE COMPLET POWERSHELL - DOMOTICS ACCESS

Guide complet pour lancer l'application sur Windows avec PowerShell.

---

## ⚙️ PRÉREQUIS (À INSTALLER AVANT)

### 1. Python 3.11+
- Télécharger : https://www.python.org/downloads/
- ✅ Cocher "Add Python to PATH" lors de l'installation
- Vérifier : `python --version`

### 2. MySQL Server 8.0+
- Télécharger : https://dev.mysql.com/downloads/installer/
- Noter votre mot de passe root
- Vérifier : `Get-Service MySQL*` (doit être "Running")

### 3. Redis pour Windows
- **Option A - MSI (recommandé)** :
  - Télécharger : https://github.com/tporadowski/redis/releases
  - Installer `Redis-x64-5.0.14.1.msi`
  - Redis démarre automatiquement comme service Windows

- **Option B - Chocolatey** :
  ```powershell
  choco install redis-64
  ```

- Vérifier : `redis-cli ping` (doit répondre "PONG")

### 4. Flutter SDK
- Télécharger : https://docs.flutter.dev/get-started/install/windows
- Ajouter au PATH : `C:\src\flutter\bin`
- Vérifier : `flutter doctor`

### 5. Android Studio (pour émulateur Android)
- Télécharger : https://developer.android.com/studio
- Installer Android SDK et créer un AVD (Android Virtual Device)

---

## 📋 ÉTAPE 1 : CONFIGURATION INITIALE (Une seule fois)

### 1.1 Créer la base de données MySQL

```powershell
# Ouvrir MySQL en ligne de commande
& "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root -p

# Dans MySQL, exécuter :
CREATE DATABASE IF NOT EXISTS move_acces CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

# Créer les tables (copier-coller tout le bloc ci-dessous)
USE move_acces;

CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(80) NOT NULL,
    prenom VARCHAR(80) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    date_naissance DATE NOT NULL,
    rue VARCHAR(120) NOT NULL,
    npa CHAR(4) NOT NULL,
    localite VARCHAR(80) NOT NULL,
    tel VARCHAR(24),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS acces_app (
    email VARCHAR(254) PRIMARY KEY,
    password_hash VARCHAR(255) NOT NULL,
    FOREIGN KEY (email) REFERENCES users(email) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS abonnement (
    abo_id INT AUTO_INCREMENT PRIMARY KEY,
    abo_id_actual VARCHAR(50),
    user_id INT NOT NULL,
    abo_state ENUM('active', 'inactive', 'pending', 'cancelled') NOT NULL DEFAULT 'pending',
    abo_name VARCHAR(100),
    abo_start_date DATE,
    abo_end_date DATE,
    abo_duration INT,
    abo_renewal BOOLEAN DEFAULT FALSE,
    abo_price DECIMAL(10,2),
    abo_slices INT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS audit_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    action VARCHAR(100) NOT NULL,
    ip_address VARCHAR(45),
    user_agent TEXT,
    details TEXT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_action (action),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

# Quitter MySQL
EXIT;
```

### 1.2 Configurer le Backend Python

```powershell
# Naviguer vers le dossier backend
cd backend

# Créer l'environnement virtuel Python
python -m venv venv

# Activer l'environnement virtuel
.\venv\Scripts\Activate.ps1

# Si erreur "Execution Policy", exécuter d'abord :
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Installer les dépendances Python
pip install --upgrade pip
pip install -r requirements.txt

# Copier le fichier de configuration
Copy-Item .env.local .env

# IMPORTANT : Éditer le fichier .env avec votre mot de passe MySQL
notepad .env
# Remplacer : DB_URL=mysql+asyncmy://root:VOTRE_MOT_DE_PASSE_MYSQL@...
```

### 1.3 Importer les données de test

```powershell
# Toujours depuis backend/ avec venv activé
Get-Content seed.sql | & "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root -p move_acces

# Vérifier que les données sont bien importées
& "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root -p -e "SELECT email, nom, prenom FROM users WHERE email='test@example.com';" move_acces
# Doit afficher : test@example.com | Dupont | Alice
```

### 1.4 Configurer Flutter

```powershell
# Ouvrir un NOUVEAU terminal PowerShell
cd ..\app

# Installer les dépendances Flutter
flutter pub get

# Vérifier que tout est OK
flutter doctor
```

---

## 🎮 ÉTAPE 2 : LANCER L'APPLICATION

### Terminal 1 - Backend (à lancer EN PREMIER)

```powershell
# 1. Naviguer vers backend
cd C:\Users\<VOTRE_NOM>\Documents\BACHELOR\Domotics-Acces\backend

# 2. Activer l'environnement virtuel
.\venv\Scripts\Activate.ps1

# 3. Vérifier que Redis tourne
redis-cli ping
# Si erreur, démarrer Redis :
# redis-server

# 4. Vérifier que MySQL tourne
Get-Service MySQL*
# Si "Stopped", démarrer :
# Start-Service MySQL80

# 5. Lancer le serveur FastAPI
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

**✅ SUCCÈS** : Vous devez voir :
```
INFO:     Uvicorn running on http://0.0.0.0:8000 (Press CTRL+C to quit)
INFO:     Started reloader process
INFO:     Started server process
INFO:     Waiting for application startup.
INFO:     Starting Move Acces API...
INFO:     Redis connection established
INFO:     Prometheus metrics enabled at /metrics
INFO:     Application startup complete.
```

**🔗 TESTER** : Ouvrir http://localhost:8000/docs dans le navigateur
- Vous devez voir la documentation Swagger interactive

⚠️ **LAISSER CE TERMINAL OUVERT**

---

### Terminal 2 - Flutter App

```powershell
# 1. Ouvrir un NOUVEAU terminal PowerShell
cd C:\Users\<VOTRE_NOM>\Documents\BACHELOR\Domotics-Acces\app

# 2. Lister les devices disponibles
flutter devices

# 3a. OPTION 1 : Émulateur Android (recommandé)
# D'abord lancer l'émulateur depuis Android Studio, puis :
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000

# 3b. OPTION 2 : Device physique Android (USB)
# Trouver votre IP locale :
ipconfig
# Chercher "Adresse IPv4" dans "Carte réseau sans fil Wi-Fi" (ex: 192.168.1.100)
# Puis lancer avec VOTRE IP :
flutter run --dart-define=API_BASE_URL=http://192.168.1.100:8000

# 3c. OPTION 3 : Chrome (web)
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

**✅ SUCCÈS** : L'application Flutter se lance et affiche l'écran de login

---

## 🧪 ÉTAPE 3 : TESTER L'APPLICATION

### Identifiants de test :
- **Email** : `test@example.com`
- **Mot de passe** : `admin`

### Scénario de test complet :

1. **Login**
   - Saisir email et mot de passe
   - Cliquer "Se connecter"
   - ✅ Navigation vers Dashboard

2. **Dashboard**
   - ✅ Affiche "Bienvenue, Alice Dupont"
   - ✅ Affiche l'email et l'ID utilisateur
   - Tirer vers le bas → ✅ Refresh des données

3. **Logout**
   - Cliquer "Se déconnecter"
   - Confirmer
   - ✅ Retour à l'écran Login

4. **Test erreur**
   - Saisir un mauvais mot de passe
   - ✅ Message d'erreur : "Identifiants invalides"

---

## 🛠️ RACCOURCIS RAPIDES

### Backend seul (après config initiale)
```powershell
cd C:\Users\<VOTRE_NOM>\Documents\BACHELOR\Domotics-Acces\backend
.\venv\Scripts\Activate.ps1
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

### Flutter seul (après config initiale)
```powershell
cd C:\Users\<VOTRE_NOM>\Documents\BACHELOR\Domotics-Acces\app
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

### Script tout-en-un (créer ce fichier : `start.ps1`)
```powershell
# start.ps1
Write-Host "=== Démarrage Backend ===" -ForegroundColor Green
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd backend; .\venv\Scripts\Activate.ps1; uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload"

Start-Sleep -Seconds 5

Write-Host "=== Démarrage Flutter ===" -ForegroundColor Green
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd app; flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000"
```

Lancer avec : `.\start.ps1`

---

## 🐛 DÉPANNAGE

### ❌ Backend : "ModuleNotFoundError: No module named 'app'"

**Cause** : Mauvais dossier ou venv non activé

**Solution** :
```powershell
cd backend
.\venv\Scripts\Activate.ps1
# Vérifier que (venv) apparaît au début de la ligne
```

### ❌ Backend : "Can't connect to MySQL server"

**Cause** : MySQL non démarré ou mauvais mot de passe dans .env

**Solution** :
```powershell
# Démarrer MySQL
Start-Service MySQL80

# Vérifier la connexion
& "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root -p -e "SHOW DATABASES;"

# Éditer .env avec le bon mot de passe
notepad backend\.env
```

### ❌ Backend : "Redis connection failed"

**Cause** : Redis non démarré

**Solution** :
```powershell
# Vérifier le service Redis
Get-Service Redis

# Si arrêté, démarrer :
Start-Service Redis

# Tester la connexion
redis-cli ping
# Doit répondre : PONG
```

### ❌ Flutter : "Connection refused" ou "Failed to connect"

**Cause** : Mauvaise URL API ou backend non lancé

**Solution** :
```powershell
# 1. Vérifier que le backend tourne sur http://localhost:8000/docs

# 2. Pour émulateur Android, utiliser :
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000

# 3. Pour device physique, utiliser votre IP locale :
ipconfig
# Copier l'IP (ex: 192.168.1.100) puis :
flutter run --dart-define=API_BASE_URL=http://192.168.1.100:8000
```

### ❌ Flutter : "Identifiants invalides"

**Cause** : Données de test non importées

**Solution** :
```powershell
cd backend
Get-Content seed.sql | & "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root -p move_acces
```

### ❌ PowerShell : "Execution Policy"

**Cause** : Scripts désactivés par Windows

**Solution** :
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

---

## 📊 TESTER L'API DIRECTEMENT

### Via Swagger UI (Interface graphique)
1. Ouvrir http://localhost:8000/docs
2. Tester `/auth/login` :
   - Cliquer sur "POST /auth/login"
   - Cliquer "Try it out"
   - Entrer :
     ```json
     {
       "email": "test@example.com",
       "password": "admin"
     }
     ```
   - Cliquer "Execute"
   - ✅ Doit retourner tokens + user info

### Via PowerShell (curl)
```powershell
# Login
$response = Invoke-WebRequest -Uri "http://localhost:8000/auth/login" `
  -Method POST `
  -Headers @{"Content-Type"="application/json"} `
  -Body '{"email":"test@example.com","password":"admin"}'

$response.Content | ConvertFrom-Json | ConvertTo-Json -Depth 10

# Récupérer le token
$data = $response.Content | ConvertFrom-Json
$token = $data.access_token

# Tester /users/me
Invoke-WebRequest -Uri "http://localhost:8000/users/me" `
  -Headers @{"Authorization"="Bearer $token"} |
  Select-Object -ExpandProperty Content
```

---

## 📝 NOTES IMPORTANTES

- **Ordre de démarrage** : TOUJOURS démarrer le backend AVANT Flutter
- **Redis & MySQL** : Doivent tourner en arrière-plan
- **Émulateur Android** : `http://10.0.2.2:8000` (IP spéciale pour localhost)
- **Device physique** : Utiliser l'IP locale (ex: `http://192.168.1.100:8000`)
- **Hot reload** : Backend et Flutter se rechargent automatiquement (--reload)
- **Tokens** : Access token expire après 15 min, refresh automatique
- **Logs** : Visible dans les terminaux pour déboguer

---

## 🎯 VALIDATION FINALE

✅ Backend démarre sans erreur
✅ Swagger accessible sur http://localhost:8000/docs
✅ POST /auth/login retourne tokens + user
✅ GET /users/me fonctionne avec Bearer token
✅ Flutter se lance et affiche l'écran login
✅ Login réussi → Navigation vers Dashboard
✅ Dashboard affiche "Bienvenue, Alice Dupont"
✅ Logout fonctionne → Retour au login
✅ Refresh fonctionne (tirer vers le bas)

---

## 📚 COMMANDES DE RÉFÉRENCE RAPIDE

```powershell
# Services Windows
Get-Service MySQL*          # Vérifier MySQL
Get-Service Redis           # Vérifier Redis
Start-Service MySQL80       # Démarrer MySQL
Start-Service Redis         # Démarrer Redis

# Redis
redis-cli ping              # Test connexion
redis-cli                   # Console Redis

# MySQL
& "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root -p

# Python
python --version            # Version Python
pip list                    # Packages installés
.\venv\Scripts\Activate.ps1 # Activer venv

# Flutter
flutter doctor              # Diagnostic
flutter devices             # Lister devices
flutter clean               # Nettoyer cache
flutter pub get             # Installer dépendances

# Réseau
ipconfig                    # Trouver IP locale
Test-NetConnection localhost -Port 8000  # Test port backend
```

---

**Bon développement ! 🚀**

Si vous rencontrez un problème, vérifiez d'abord :
1. Les services (MySQL, Redis) tournent
2. Le backend est démarré et accessible
3. L'URL API dans Flutter est correcte
4. Les données de test sont importées

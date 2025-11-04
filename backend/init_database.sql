-- ============================================================================
-- DOMOTICS ACCESS - Initialisation complète de la base de données
-- ============================================================================
-- Ce script crée toutes les tables nécessaires pour l'application
-- Exécuter avec : mysql -u root -p move_acces < init_database.sql
-- ============================================================================

-- Créer la base de données si elle n'existe pas
CREATE DATABASE IF NOT EXISTS move_acces CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE move_acces;

-- ============================================================================
-- TABLE : users
-- ============================================================================
CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(80) NOT NULL COMMENT 'Nom de famille',
    prenom VARCHAR(80) NOT NULL COMMENT 'Prénom',
    email VARCHAR(254) NOT NULL UNIQUE COMMENT 'Email (unique)',
    date_naissance DATE NOT NULL COMMENT 'Date de naissance',
    rue VARCHAR(120) NOT NULL COMMENT 'Adresse postale',
    npa CHAR(4) NOT NULL COMMENT 'Code postal (4 chiffres)',
    localite VARCHAR(80) NOT NULL COMMENT 'Ville',
    tel VARCHAR(24) COMMENT 'Numéro de téléphone (optionnel)',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Table des utilisateurs de l\'application';

-- ============================================================================
-- TABLE : acces_app
-- ============================================================================
CREATE TABLE IF NOT EXISTS acces_app (
    email VARCHAR(254) PRIMARY KEY COMMENT 'Email (PK et FK vers users)',
    password_hash VARCHAR(255) NOT NULL COMMENT 'Hash bcrypt du mot de passe',
    FOREIGN KEY (email) REFERENCES users(email)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Table des identifiants de connexion (mots de passe)';

-- ============================================================================
-- TABLE : abonnement
-- ============================================================================
CREATE TABLE IF NOT EXISTS abonnement (
    abo_id INT AUTO_INCREMENT PRIMARY KEY,
    abo_id_actual VARCHAR(50) COMMENT 'ID externe de l\'abonnement',
    user_id INT NOT NULL COMMENT 'FK vers users',
    abo_state ENUM('active', 'inactive', 'pending', 'cancelled') NOT NULL DEFAULT 'pending',
    abo_name VARCHAR(100) COMMENT 'Nom/type de l\'abonnement',
    abo_start_date DATE COMMENT 'Date de début',
    abo_end_date DATE COMMENT 'Date de fin',
    abo_duration INT COMMENT 'Durée en jours',
    abo_renewal BOOLEAN DEFAULT FALSE COMMENT 'Renouvellement automatique',
    abo_price DECIMAL(10,2) COMMENT 'Prix',
    abo_slices INT COMMENT 'Nombre de tranches',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_state (abo_state)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Table des abonnements utilisateurs';

-- ============================================================================
-- TABLE : audit_logs
-- ============================================================================
CREATE TABLE IF NOT EXISTS audit_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT COMMENT 'FK vers users (nullable pour actions anonymes)',
    action VARCHAR(100) NOT NULL COMMENT 'Type d\'action (login, logout, etc.)',
    ip_address VARCHAR(45) COMMENT 'Adresse IP (IPv4 ou IPv6)',
    user_agent TEXT COMMENT 'User agent du client',
    details TEXT COMMENT 'Détails supplémentaires (JSON)',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_action (action),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Logs d\'audit pour la sécurité et le suivi des actions';

-- ============================================================================
-- Afficher les tables créées
-- ============================================================================
SHOW TABLES;

-- ============================================================================
-- Afficher la structure de chaque table
-- ============================================================================
DESCRIBE users;
DESCRIBE acces_app;
DESCRIBE abonnement;
DESCRIBE audit_logs;

-- ============================================================================
-- FIN DU SCRIPT
-- ============================================================================
SELECT 'Base de données initialisée avec succès!' AS Message;

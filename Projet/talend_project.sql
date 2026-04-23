-- Nous avons commencé par créer cette base de donnée sur mysql 
CREATE DATABASE Talend_Project;
USE Talend_Project;

-- Nous avons crée la table de contexte pour la connexion à la base de donnée
-- Nous créons une base de données dans laquelle sera ces données de contexte
CREATE DATABASE Talend_Project_ParamLog;
USE Talend_Project_ParamLog;
DROP TABLE IF EXISTS Contexte;
CREATE TABLE Contexte (
    `key` VARCHAR(255) PRIMARY KEY,
    `value` VARCHAR(255)
);

-- Nous l'avons remplie comme ceci avec les données qu'on remplie manuellement sur talend 
INSERT INTO Contexte (`key`, `value`) VALUES
('serverName', 'localhost'),
('dataBase', 'Talend_Project'),
('port', '3306'),
('utilisateur', 'root'),
('password', 'MontMotDePasse'), -- J'ai remplacé "MonMotDePasse" avant de lancer les jobs 
('additionalParam', 'noDatetimeStringSync=true&serverTimezone=Europe/Paris'); -- Ceci était pour éviter les problèmes de timezone

SELECT * FROM Contexte;

-- Pour la suite (Schéma en étoile), on utilise la base de données Talend_Project (celle qui va contenir nos tables de dimension et de faits)
USE Talend_Project;
-- Les fichiers excel ont été chargés depuis talend en forme de métadonnées
-- Après cela nous avons vérifié l'existence des données dans les tables depuis mysql 
SELECT * FROM hypermarche;
SELECT * FROM objectifs_ventes;

-- Juste pour se rassurer du nombre de lignes 
SELECT COUNT(*) as nb_hypermarche FROM hypermarche; -- 10000
SELECT COUNT(*) as nb_objectifs FROM objectifs_ventes; -- 4522

# ----------------- Création des tables de dimension et remplissage de ces dernières depuis talend -------------------------------# 

# D_Client
DROP TABLE D_Client;
CREATE TABLE D_Client (
    ID_client VARCHAR(100) PRIMARY KEY,
    Nom_du_client VARCHAR(100),
    Segment VARCHAR(50),
    Ville VARCHAR(100),
    Region VARCHAR(100),
    Pays VARCHAR(100),
    Zone_geographique VARCHAR(100)
);

# -- Ensuite cette table a été remplie depuis Talend via le job Load_D_Client: les doublons ont été supprimés avec le composant tUniqueRow
SELECT * FROM D_Client;
SELECT Ville FROM D_Client;

# D_Produit
DROP TABLE D_Produit;
CREATE TABLE D_Produit (
    ID_produit VARCHAR(20) PRIMARY KEY,
    Nom_du_produit VARCHAR(200),
    Categorie VARCHAR(100),
    Sous_categorie VARCHAR(100)
);

# Pareillement, un job a été crée pour chargé les données dans cette table depuis talend en partant du fichier hypermarché
SELECT * FROM D_Produit;

# D_Date
DROP TABLE D_Date;
CREATE TABLE D_Date (
    ID_date INT AUTO_INCREMENT PRIMARY KEY,
    date_value DATE
);

# Pareil pour remplir cette table, un job Load_D_Date a été crée, dans lequel j'ai récupéré les dates d'expédition et celle de commande pour 
# former une seule dimension de date ainsi on va utiliser l'id pour savoir quel id est date de commande et quel id est date d'expédition 
SELECT * FROM D_Date; -- Ainsi nous avons les dates de manière unique 

# Création de la table de faits et remplissage depuis talend via les jointures avec tmap

DROP TABLE F_Vente;
CREATE TABLE F_Vente (
    ID_vente INT AUTO_INCREMENT PRIMARY KEY,
    
    ID_client VARCHAR(100),
    ID_produit VARCHAR(100),
    ID_date_de_commande INT,
    ID_date_d_expedition INT,
    
    ID_commande VARCHAR(100),
    Quantite INT,
	Montant_des_ventes DECIMAL(12,2),
	Profit DECIMAL(12,2),
	Remise DECIMAL(5,2),
    Objectif_de_vente INT, -- Une jointure interne a été faire sur talend entre la table Objectifs_ventes et Hypermarche sur les 
    -- les colonnes date_de_commande, segment et categorie afin d'obtenir les valeurs de cette variable 

    FOREIGN KEY (ID_client) REFERENCES D_Client(ID_client),
    FOREIGN KEY (ID_produit) REFERENCES D_Produit(ID_produit),
    FOREIGN KEY (ID_date_de_commande) REFERENCES D_Date(ID_date),
    FOREIGN KEY (ID_date_d_expedition) REFERENCES D_Date(ID_date)
);

# Pareil ici,la table a été remplie depuis talend avec le job Load_F_Vente, deux lookup pour la D_Date afin de récupérer les id de 
# date de commande et ceux de date d'expédition via les jointures qui ont été faites sur tmap

SELECT * FROM F_Vente;

SELECT Segment, COUNT(Montant_des_ventes) from F_vente f join D_client dc on f.ID_client = dc.ID_client group by Segment; 
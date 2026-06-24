// ============================================================
//  PROJET NOSQL — Système de gestion universitaire
//  Fichier : 00_contraintes_et_import.cypher
//  Description : Création des contraintes d'unicité et import
//                des données depuis les fichiers CSV
//  Ordre d'exécution : PREMIÈRE ÉTAPE (avant tout le reste)
// ============================================================


// ------------------------------------------------------------
//  ÉTAPE 1 — Contraintes d'unicité
//  À exécuter UNE SEULE FOIS avant tout chargement de données
// ------------------------------------------------------------

CREATE CONSTRAINT IF NOT EXISTS FOR (e:Etudiant)   REQUIRE e.matricule IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (c:Cours)      REQUIRE c.code IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (p:Professeur) REQUIRE p.id IS UNIQUE;


// ------------------------------------------------------------
//  ÉTAPE 2 — Chargement des nœuds Etudiant
// ------------------------------------------------------------

LOAD CSV WITH HEADERS FROM 'file:///etudiants.csv' AS row
MERGE (e:Etudiant {matricule: row.matricule})
SET e.nom             = row.nom,
    e.prenom          = row.prenom,
    e.annee_naissance = toInteger(row.annee_naissance);


// ------------------------------------------------------------
//  ÉTAPE 3 — Chargement des nœuds Cours
// ------------------------------------------------------------

LOAD CSV WITH HEADERS FROM 'file:///cours.csv' AS row
MERGE (c:Cours {code: row.code})
SET c.intitule    = row.intitule,
    c.credits     = toInteger(row.credits),
    c.departement = row.departement;


// ------------------------------------------------------------
//  ÉTAPE 4 — Chargement des nœuds Professeur
// ------------------------------------------------------------

LOAD CSV WITH HEADERS FROM 'file:///professeurs.csv' AS row
MERGE (p:Professeur {id: row.id})
SET p.nom        = row.nom,
    p.specialite = row.specialite;


// ------------------------------------------------------------
//  ÉTAPE 5 — Relations INSCRIT_A : (Etudiant)-[INSCRIT_A]->(Cours)
// ------------------------------------------------------------

LOAD CSV WITH HEADERS FROM 'file:///inscriptions.csv' AS row
MATCH (e:Etudiant {matricule: row.matricule_etudiant})
MATCH (c:Cours    {code: row.code_cours})
MERGE (e)-[r:INSCRIT_A {annee: toInteger(row.annee)}]->(c)
SET r.note = toFloat(row.note);


// ------------------------------------------------------------
//  ÉTAPE 6 — Relations ENSEIGNE : (Professeur)-[ENSEIGNE]->(Cours)
// ------------------------------------------------------------

LOAD CSV WITH HEADERS FROM 'file:///enseignements.csv' AS row
MATCH (p:Professeur {id: row.id_prof})
MATCH (c:Cours      {code: row.code_cours})
MERGE (p)-[:ENSEIGNE]->(c);


// ------------------------------------------------------------
//  ÉTAPE 7 — Relations PREREQUIS_DE : (Cours)-[PREREQUIS_DE]->(Cours)
// ------------------------------------------------------------

LOAD CSV WITH HEADERS FROM 'file:///prerequis.csv' AS row
MATCH (c1:Cours {code: row.code_cours})
MATCH (c2:Cours {code: row.code_prerequis})
MERGE (c1)-[:PREREQUIS_DE]->(c2);

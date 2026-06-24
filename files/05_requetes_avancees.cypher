// ============================================================
//  PROJET NOSQL — Système de gestion universitaire
//  Fichier : 05_requetes_avancees.cypher
//  Partie 5 — Requêtes avancées, algorithmes de graphe,
//              indexation et export APOC
//  Exercices : 20 à 25
// ============================================================


// ------------------------------------------------------------
//  Ex. 20 — Audience réelle par professeur (OPTIONAL MATCH)
//  Objectif : Lister tous les professeurs avec le nombre
//             d'étudiants distincts qu'ils touchent
//             (y compris les profs sans inscriptions → 0)
// ------------------------------------------------------------

MATCH (p:Professeur)
OPTIONAL MATCH (p)-[:ENSEIGNE]->(c:Cours)<-[:INSCRIT_A]-(e:Etudiant)
RETURN p.nom             AS professeur,
       count(DISTINCT e) AS nb_etudiants
ORDER BY nb_etudiants DESC;


// ------------------------------------------------------------
//  Ex. 21 — Plus court chemin entre deux étudiants
//  Objectif : Déterminer le chemin le plus court reliant
//             E001 et E006 en traversant n'importe quelle
//             relation (cours communs, etc.)
// ------------------------------------------------------------

MATCH (a:Etudiant {matricule: 'E001'}),
      (b:Etudiant {matricule: 'E006'})
MATCH path = shortestPath((a)-[*]-(b))
RETURN [node IN nodes(path) | coalesce(node.matricule, node.code, node.id, node.nom)]
         AS noeuds_traverses,
       length(path) AS longueur;


// ------------------------------------------------------------
//  Ex. 22 — Camarades de classe
//  Objectif : Identifier les étudiants partageant au moins
//             2 cours avec E001, avec le détail des cours communs
// ------------------------------------------------------------

MATCH (e1:Etudiant {matricule: 'E001'})-[:INSCRIT_A]->(c:Cours)<-[:INSCRIT_A]-(e2:Etudiant)
WHERE e1 <> e2
WITH e2,
     collect(c.code) AS cours_communs,
     count(c)        AS nb_communs
WHERE nb_communs >= 2
RETURN e2.matricule  AS matricule,
       e2.prenom     AS prenom,
       e2.nom        AS nom,
       nb_communs    AS nb_cours_communs,
       cours_communs AS liste_cours_communs
ORDER BY nb_communs DESC;


// ------------------------------------------------------------
//  Ex. 23 — Moyenne par département via sous-requête CALL {}
//  Objectif : Calculer, pour chaque département, la moyenne
//             des moyennes obtenues par cours
//
//  Remarque : la syntaxe CALL (c) { WITH c ... } transmet
//  explicitement la variable à la sous-requête (Neo4j 5+).
// ------------------------------------------------------------

MATCH (c:Cours)
CALL {
    WITH c
    MATCH (e:Etudiant)-[r:INSCRIT_A]->(c)
    RETURN avg(r.note) AS moy_cours
}
WITH c.departement AS departement, avg(moy_cours) AS moyenne_departement
RETURN departement,
       round(moyenne_departement * 100) / 100 AS moyenne
ORDER BY moyenne DESC;


// ------------------------------------------------------------
//  Ex. 24 — Index et plan d'exécution
//  Objectif : Créer les index utiles, puis comparer les plans
//             EXPLAIN (sans exécution) et PROFILE (avec métriques)
// ------------------------------------------------------------

// -- Création des index --------------------------------------
CREATE INDEX etudiant_nom       IF NOT EXISTS FOR (e:Etudiant)   ON (e.nom);
CREATE INDEX etudiant_matricule IF NOT EXISTS FOR (e:Etudiant)   ON (e.matricule);
CREATE INDEX cours_departement  IF NOT EXISTS FOR (c:Cours)      ON (c.departement);
CREATE INDEX cours_credits      IF NOT EXISTS FOR (c:Cours)      ON (c.credits);
CREATE INDEX professeur_nom     IF NOT EXISTS FOR (p:Professeur) ON (p.nom);

// -- EXPLAIN : plan logique sans exécution -------------------
EXPLAIN
MATCH (e:Etudiant {nom: 'Diallo'})
RETURN e;

// -- PROFILE : exécution avec métriques réelles --------------
//    Vérifier : NodeByLabelScan → NodeIndexSeek après index
PROFILE
MATCH (e:Etudiant)-[r:INSCRIT_A]->(c:Cours)
WHERE c.departement = 'Informatique'
RETURN e.nom, c.intitule, r.note
ORDER BY r.note DESC;


// ------------------------------------------------------------
//  Ex. 25 — APOC : export JSON et traitement par lots
//  Objectif : Exporter les étudiants en JSON, effectuer une
//             mise à jour en batch, puis exporter en streaming
//
//  Prérequis : plugin APOC installé et activé dans Neo4j
// ------------------------------------------------------------

// -- 1. Export JSON via apoc.convert.toJson ------------------
MATCH (e:Etudiant)
RETURN apoc.convert.toJson(collect({
  matricule: e.matricule,
  nom:       e.nom,
  prenom:    e.prenom,
  email:     e.email
})) AS etudiants_json;

// -- 2. Mise à jour en batch : ajout du statut 'actif' -------
CALL apoc.periodic.iterate(
  "MATCH (e:Etudiant) RETURN e",
  "SET e.statut = 'actif'",
  {
    batchSize: 100,
    parallel:  false
  }
)
YIELD batches, total, errorMessages
RETURN batches, total, errorMessages;

// -- 3. Export JSON en mode streaming (Neo4j Desktop) --------
CALL apoc.export.json.query(
  "MATCH (e:Etudiant) RETURN e",
  null,
  {stream: true}
)
YIELD data
RETURN data;

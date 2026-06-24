// ============================================================
//  PROJET NOSQL — Système de gestion universitaire
//  Fichier : 03_agregations_et_statistiques.cypher
//  Partie 3 — Agrégation et statistiques
//  Exercices : 11 à 14
// ============================================================


// ------------------------------------------------------------
//  Ex. 11 — Moyenne, note min et max par cours
//  Objectif : Calculer, pour chaque cours, le nombre
//             d'inscrits, la moyenne, la note minimale et
//             maximale — cours avec au moins 2 inscrits
//
//  Remarque Cypher : nb_inscrits doit être calculé dans la
//  clause WITH AVANT d'être utilisé dans le WHERE.
// ------------------------------------------------------------

MATCH (e:Etudiant)-[r:INSCRIT_A]->(c:Cours)
WITH c,
     count(e)      AS nb_inscrits,
     avg(r.note)   AS moyenne,
     min(r.note)   AS note_min,
     max(r.note)   AS note_max
WHERE nb_inscrits >= 2
RETURN c.code      AS code,
       c.intitule  AS cours,
       nb_inscrits,
       round(moyenne * 100) / 100 AS moyenne,
       note_min,
       note_max
ORDER BY moyenne DESC;


// ------------------------------------------------------------
//  Ex. 12 — Top 5 des étudiants par moyenne générale
//  Objectif : Identifier les cinq étudiants ayant la
//             meilleure moyenne toutes matières confondues
// ------------------------------------------------------------

MATCH (e:Etudiant)-[r:INSCRIT_A]->(c:Cours)
WITH e, avg(r.note) AS moyenne_generale
RETURN e.matricule AS matricule,
       e.prenom    AS prenom,
       e.nom       AS nom,
       round(moyenne_generale * 100) / 100 AS moyenne_generale
ORDER BY moyenne_generale DESC
LIMIT 5;


// ------------------------------------------------------------
//  Ex. 13 — Distribution des notes par tranche
//  Objectif : Répartir l'ensemble des notes en 5 tranches
//             et compter le nombre de notes par tranche
//
//  Remarque Cypher : un alias défini dans WITH ne peut pas
//  être réutilisé dans la même clause WITH.
//  Ici le CASE est directement dans le WITH initial.
// ------------------------------------------------------------

MATCH (e:Etudiant)-[r:INSCRIT_A]->(c:Cours)
WITH r.note AS note,
     CASE
       WHEN r.note < 10                       THEN '1. [< 10]'
       WHEN r.note >= 10 AND r.note < 12      THEN '2. [10-12['
       WHEN r.note >= 12 AND r.note < 14      THEN '3. [12-14['
       WHEN r.note >= 14 AND r.note < 16      THEN '4. [14-16['
       ELSE                                        '5. [>= 16]'
     END AS tranche
RETURN tranche, count(*) AS nb_notes
ORDER BY tranche;


// ------------------------------------------------------------
//  Ex. 14 — Charge et audience par professeur
//  Objectif : Pour chaque professeur, calculer le nombre
//             de cours enseignés, le nombre d'étudiants
//             distincts touchés et le total de crédits couverts
//
//  Note : OPTIONAL MATCH pour inclure les profs sans étudiants
// ------------------------------------------------------------

MATCH (p:Professeur)-[:ENSEIGNE]->(c:Cours)
WITH p, count(c) AS nb_cours, sum(c.credits) AS total_credits
OPTIONAL MATCH (p)-[:ENSEIGNE]->(c2:Cours)<-[:INSCRIT_A]-(e:Etudiant)
RETURN p.nom             AS professeur,
       p.specialite      AS specialite,
       nb_cours,
       count(DISTINCT e) AS nb_etudiants,
       total_credits
ORDER BY nb_etudiants DESC;

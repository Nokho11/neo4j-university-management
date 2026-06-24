// ============================================================
//  PROJET NOSQL — Système de gestion universitaire
//  Fichier : 01_exploration_de_base.cypher
//  Partie 1 — Lecture et exploration simple
//  Exercices : 1 à 5
// ============================================================


// ------------------------------------------------------------
//  Ex. 1 — Liste de tous les étudiants
//  Objectif : Afficher l'ensemble des étudiants triés
//             par ordre alphabétique de nom
// ------------------------------------------------------------

MATCH (e:Etudiant)
RETURN e.prenom AS prenom, e.nom AS nom, e.matricule AS matricule
ORDER BY e.nom ASC;


// ------------------------------------------------------------
//  Ex. 2 — Recherche par nom
//  Objectif : Retrouver les informations d'un étudiant
//             à partir de son nom de famille
// ------------------------------------------------------------

MATCH (e:Etudiant {nom: 'Diallo'})
RETURN
  e.matricule       AS Matricule,
  e.prenom          AS Prenom,
  e.nom             AS Nom,
  e.annee_naissance AS Naissance;


// ------------------------------------------------------------
//  Ex. 3 — Cours à fort coefficient
//  Objectif : Lister les cours dont le nombre de crédits
//             est strictement supérieur à 3, du plus élevé
//             au plus faible
// ------------------------------------------------------------

MATCH (c:Cours)
WHERE c.credits > 3
RETURN c.code AS code, c.intitule AS intitule, c.credits AS credits
ORDER BY c.credits DESC;


// ------------------------------------------------------------
//  Ex. 4 — Filtrage par département
//  Objectif : Lister les cours du département Informatique,
//             triés par code
// ------------------------------------------------------------

MATCH (c:Cours {departement: 'Informatique'})
RETURN c.code AS code, c.intitule AS intitule
ORDER BY c.code;


// ------------------------------------------------------------
//  Ex. 5 — Répartition des nœuds par type (label)
//  Objectif : Vérifier la cohérence du chargement en comptant
//             le nombre de nœuds par étiquette
// ------------------------------------------------------------

MATCH (n)
RETURN labels(n)[0] AS label, count(n) AS total
ORDER BY total DESC;

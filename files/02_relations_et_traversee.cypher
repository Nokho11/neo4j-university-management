// ============================================================
//  PROJET NOSQL — Système de gestion universitaire
//  Fichier : 02_relations_et_traversee.cypher
//  Partie 2 — Relations et traversée du graphe
//  Exercices : 6 à 10
// ============================================================


// ------------------------------------------------------------
//  Ex. 6 — Cours suivis par un étudiant
//  Objectif : Lister les cours suivis par un étudiant donné
//             ainsi que la note obtenue
// ------------------------------------------------------------

MATCH (e:Etudiant {nom: 'Ndiaye'})-[r:INSCRIT_A]->(c:Cours)
RETURN c.code AS code, c.intitule AS cours, r.note AS note
ORDER BY c.code;


// ------------------------------------------------------------
//  Ex. 7 — Étudiants inscrits à un cours
//  Objectif : Lister, pour un cours donné, les étudiants
//             inscrits classés par note décroissante
// ------------------------------------------------------------

MATCH (e:Etudiant)-[r:INSCRIT_A]->(c:Cours {code: 'INFO301'})
RETURN e.matricule AS matricule,
       e.prenom    AS prenom,
       e.nom       AS nom,
       r.note      AS note
ORDER BY r.note DESC;


// ------------------------------------------------------------
//  Ex. 8 — Charge d'enseignement par professeur
//  Objectif : Pour chaque professeur, lister les cours
//             enseignés et leur nombre
// ------------------------------------------------------------

MATCH (p:Professeur)-[:ENSEIGNE]->(c:Cours)
RETURN p.nom               AS professeur,
       collect(c.intitule) AS cours,
       count(c)            AS nb_cours
ORDER BY nb_cours DESC;


// ------------------------------------------------------------
//  Ex. 9 — Triangulation étudiant / cours / professeur
//  Objectif : Pour chaque étudiant, identifier le professeur
//             responsable de chacun de ses cours
// ------------------------------------------------------------

MATCH (e:Etudiant)-[:INSCRIT_A]->(c:Cours)<-[:ENSEIGNE]-(p:Professeur)
RETURN e.nom      AS etudiant,
       c.code     AS code_cours,
       c.intitule AS cours,
       p.nom      AS professeur
ORDER BY e.nom, c.code;


// ------------------------------------------------------------
//  Ex. 10 — Chaîne de prérequis récursive
//  Objectif : Déterminer, pour un cours donné, l'ensemble
//             de ses prérequis directs ET indirects,
//             avec la profondeur du chemin parcouru
//  Note : sans borne supérieure ([:PREREQUIS_DE*1..])
//         → adapter selon la topologie du graphe
// ------------------------------------------------------------

MATCH path = (c:Cours {code: 'PROJET501'})-[:PREREQUIS_DE*1..]->(pre:Cours)
RETURN pre.code     AS code_prerequis,
       pre.intitule AS intitule,
       length(path) AS profondeur
ORDER BY profondeur ASC;

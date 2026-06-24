// ============================================================
//  PROJET NOSQL — Système de gestion universitaire
//  Fichier : 04_modifications_du_graphe.cypher
//  Partie 4 — Création, mise à jour et suppression (CRUD)
//  Exercices : 15 à 19
//
//  ⚠️  ATTENTION : ces requêtes MODIFIENT les données.
//      Les exécuter dans l'ordre pour reproduire les résultats
//      du rapport. Ex. 16 dépend de Ex. 15.
// ============================================================


// ------------------------------------------------------------
//  Ex. 15 — Création d'un nouvel étudiant
//  Objectif : Créer un étudiant s'il n'existe pas déjà,
//             en s'appuyant sur son matricule (MERGE)
// ------------------------------------------------------------

MERGE (e:Etudiant {matricule: 'E021'})
ON CREATE SET e.nom             = 'Sarr',
              e.prenom          = 'Ibrahima',
              e.annee_naissance = 2003
ON MATCH SET  e.nom             = 'Sarr',
              e.prenom          = 'Ibrahima',
              e.annee_naissance = 2003
RETURN e;


// ------------------------------------------------------------
//  Ex. 16 — Inscription à un cours
//  Objectif : Inscrire l'étudiant E021 au cours INFO101
//             avec une note de 14.5 pour l'année 2024
//  Prérequis : Ex. 15 doit avoir été exécuté
// ------------------------------------------------------------

MATCH (e:Etudiant {matricule: 'E021'})
MATCH (c:Cours    {code: 'INFO101'})
MERGE (e)-[r:INSCRIT_A {annee: 2024}]->(c)
SET r.note = 14.5
RETURN e.prenom + ' ' + e.nom AS etudiant,
       c.intitule              AS cours,
       r.note                  AS note;


// ------------------------------------------------------------
//  Ex. 17 — Génération automatique des emails
//  Objectif : Attribuer une adresse email institutionnelle
//             à chaque étudiant (format : prenom.nom@univ.sn)
//
//  Remarque Cypher 5 : l'opérateur + est utilisé ici pour
//  la concaténation. Le rapport utilise ||, les deux
//  fonctionnent selon la version Neo4j.
// ------------------------------------------------------------

MATCH (e:Etudiant)
SET e.email = toLower(e.prenom) + '.' + toLower(e.nom) + '@univ.sn'
RETURN e.matricule AS matricule,
       e.prenom    AS prenom,
       e.nom       AS nom,
       e.email     AS email
ORDER BY e.nom;


// ------------------------------------------------------------
//  Ex. 18 — Suppression d'une inscription (relation seulement)
//  Objectif : Désinscrire E001 du cours MATH101 sans
//             supprimer les nœuds Etudiant et Cours
// ------------------------------------------------------------

MATCH (e:Etudiant {matricule: 'E001'})-[r:INSCRIT_A]->(c:Cours {code: 'MATH101'})
DELETE r
RETURN 'Relation supprimée : E001 -> MATH101' AS resultat;


// ------------------------------------------------------------
//  Ex. 19 — Suppression d'un professeur et ses relations
//  Objectif : Supprimer le professeur P010 (Gaye) ainsi que
//             TOUTES ses relations (DETACH DELETE)
//
//  ⚠️  Irréversible : le nœud et toutes ses arêtes
//      sont définitivement supprimés du graphe.
// ------------------------------------------------------------

MATCH (p:Professeur {id: 'P010'})
DETACH DELETE p
RETURN 'Professeur P010 (Gaye) supprimé avec toutes ses relations' AS resultat;

# Requêtes Cypher — Système de gestion universitaire Neo4j

Projet NoSQL · Master 1 Big Data Analytics · UNCHK · 2024–2025  
Réalisé par : **Ibrahima Gabar DIOP**, **Ndèye Sokhna NOKHO**, **Isselmou Sidi OUMOU**  
Encadrant : M. Abdou Karim CISSOKHO

---

## Structure des fichiers

| Fichier | Partie | Exercices | Description |
|---|---|---|---|
| `00_import/00_contraintes_et_import.cypher` | Import | — | Contraintes d'unicité + chargement CSV |
| `01_exploration/01_exploration_de_base.cypher` | Partie 1 | Ex. 1–5 | Lecture, tri, filtrage simple |
| `02_relations/02_relations_et_traversee.cypher` | Partie 2 | Ex. 6–10 | Parcours de relations, prérequis récursifs |
| `03_agregations/03_agregations_et_statistiques.cypher` | Partie 3 | Ex. 11–14 | Moyenne, distribution, statistiques |
| `04_modifications/04_modifications_du_graphe.cypher` | Partie 4 | Ex. 15–19 | CRUD : création, mise à jour, suppression |
| `05_avancees/05_requetes_avancees.cypher` | Partie 5 | Ex. 20–25 | shortestPath, CALL {}, index, APOC |

---

## Ordre d'exécution recommandé

```
1. 00_contraintes_et_import.cypher   ← toujours en premier
2. 01_exploration_de_base.cypher
3. 02_relations_et_traversee.cypher
4. 03_agregations_et_statistiques.cypher
5. 04_modifications_du_graphe.cypher  ← modifie les données
6. 05_requetes_avancees.cypher
```

> ⚠️ Les exercices 18 et 19 (fichier 04) suppriment des données de façon irréversible.  
> ⚠️ L'exercice 25 (fichier 05) nécessite le plugin **APOC**.

---

## Environnement technique

- Neo4j Community Edition **5.24.1**
- Cypher version 5
- Plugin APOC (exercice 25 uniquement)
- Fichiers CSV à placer dans le répertoire `import/` de Neo4j

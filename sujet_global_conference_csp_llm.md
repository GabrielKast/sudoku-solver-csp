# Dossier de synthèse — du Sudoku au CSP, et de la résolution technique à la démarche avec les LLM

**Document de cadrage général**  
**Statut :** synthèse évolutive des intentions, idées et pistes de travail  
**Projet :** concevoir un solveur de CSP illustré par le Sudoku, puis préparer une conférence sur la démarche de résolution et de conception assistée par LLM.

## 1. Vue d’ensemble

Le projet part d’un problème familier — résoudre un Sudoku — pour explorer une démarche d’ingénierie plus générale :

1. comprendre et formaliser le problème ;
2. rechercher une abstraction adaptée, en l’occurrence le CSP (*Constraint Satisfaction Problem*) ;
3. concevoir un moteur générique de résolution ;
4. étudier une architecture de propagation événementielle ;
5. implémenter et vérifier le solveur ;
6. utiliser ChatGPT, Claude ou d’autres LLM pour explorer les modèles, comparer les choix architecturaux, challenger les décisions, documenter et aider à implémenter ;
7. envisager le transfert du moteur ou de la conception vers un autre langage ou un autre problème CSP ;
8. tirer de cette expérience un récit de conférence centré sur la manière de travailler avec les LLM.

Le sujet de conférence privilégié est **méta** : il ne s’agit pas seulement de montrer un solveur produit avec une IA, mais de raconter comment un développeur s’appuie sur les LLM pour passer du problème à l’abstraction, de l’abstraction à l’architecture, puis à l’implémentation et à la validation.

## 2. Le cas technique : résoudre un Sudoku par un moteur CSP

Le Sudoku constitue un terrain d’expérimentation choisi pour sa simplicité apparente et ses règles faciles à expliquer.

Le modèle CSP décrit le problème à l’aide de :
- **variables** : les cellules de la grille ;
- **domaines** : les valeurs admissibles pour chaque cellule ;
- **contraintes** : les règles de lignes, colonnes et blocs.

L’objectif est de ne pas confondre le modèle du Sudoku avec le moteur de résolution : le Sudoku doit devenir un modèle consommateur d’un moteur CSP générique.

### Architecture envisagée

La piste technique privilégiée est une propagation événementielle :
- lorsqu’un domaine est réduit, un changement est signalé ;
- les propagateurs liés à la variable modifiée sont activés ;
- une worklist organise les propagateurs à réexécuter ;
- la propagation se poursuit jusqu’à un point fixe ou jusqu’à détecter une contradiction ;
- la recherche et les décisions d’exploration sont séparées de la propagation.

Cette architecture est un choix à comparer et à valider, et non une conclusion de supériorité a priori. Le travail de conception doit examiner d’autres options (recalcul global, worklist, historique, état immuable par branche, trail, agents/processus, etc.) et expliciter leurs compromis.

Le langage de référence envisagé pour l’implémentation est Elixir.

## 3. La démarche de conception assistée par LLM

Le LLM est envisagé comme partenaire d’exploration et de critique, non comme autorité finale.

Il peut contribuer à :
- reformuler et clarifier le problème ;
- explorer plusieurs abstractions et architectures candidates ;
- comparer les compromis ;
- poser des questions critiques et repérer des incohérences ;
- rechercher des références scientifiques et aider à les synthétiser ;
- produire des documents de conception, spécifications, tests et plans ;
- aider à reconstruire une implémentation à partir d’artefacts documentés.

Le développeur garde la responsabilité :
- de la formulation exacte du problème ;
- des décisions architecturales ;
- de la vérification des sources ;
- de la validation par tests, invariants et résultats d’exécution.

### Hypothèse de travail sur l’évolution du rôle du développeur

**[Hypothèse de travail]** Les LLM peuvent permettre de déléguer une partie de l’exploration de l’espace des solutions. Le développeur peut alors investir davantage dans la formulation du problème, la comparaison des alternatives, les arbitrages et la validation.

Cette hypothèse ne doit pas être présentée comme une loi universelle ni comme une opposition simpliste entre « avant LLM » et « après LLM ». Elle doit être illustrée par le cheminement réel du projet.

## 4. Une piste transversale : rendre visibles les statuts épistémiques

Une idée jugée particulièrement intéressante consiste à distinguer explicitement les statuts des affirmations, avec des libellés visuels — éventuellement colorés — dans les échanges et documents :

| Catégorie | Signification |
|---|---|
| **Établi / sourcé** | Affirmation appuyée par une source identifiable effectivement consultée |
| **Connaissance générale** | Connaissance du modèle ou savoir général, sans vérification spécifique dans l’échange |
| **Déduction** | Conclusion obtenue à partir d’éléments ou de prémisses explicités |
| **Hypothèse** | Proposition plausible qui reste à tester ou confirmer |
| **Proposition originale — à vérifier** | Construction proposée dans l’échange sans référence spécifique identifiée ; ne signifie pas que l’idée est absolument nouvelle |

L’intérêt potentiel est d’aider à calibrer la confiance, distinguer source et raisonnement, repérer ce qui doit être vérifié et rendre le dialogue plus lisible.

**[Hypothèse]** Cette représentation visuelle pourrait constituer une discipline de travail utile et un élément de la conférence. Elle ne garantit cependant pas la fiabilité d’une source ni la validité d’une déduction. Sa place exacte dans le talk reste ouverte : élément central, courte séquence transversale ou piste pour une autre conférence.

## 5. Deux effets « waouh » envisagés

### 5.1 Transfert vers un autre langage

À partir des documents produits — modèle, architecture, décisions, invariants et tests — demander à un LLM de reconstruire le solveur dans un autre langage.

L’effet attendu est de montrer que les artefacts de conception peuvent être réutilisés au-delà du langage d’implémentation initial.

La nouvelle implémentation devra être vérifiée : la génération par LLM ne constitue pas en soi une preuve de conformité.

### 5.2 Transfert vers un autre problème CSP

Explorer une deuxième application réelle, sans nécessairement la développer intégralement.

Exemple : un petit problème de planning d’équipe. Les variables pourraient représenter des affectations de personnes à des créneaux ; les domaines, les affectations admissibles ; les contraintes, les disponibilités, les compétences, les repos ou la couverture nécessaire.

Le planning infirmier hospitalier est une inspiration possible, mais un planning hospitalier réel est nettement plus complexe. L’objectif initial serait un modèle jouet pédagogique, pour tester si le moteur peut être réutilisé avec un modèle métier différent.

**Statut : piste exploratoire, faisabilité et périmètre à déterminer.**

## 6. Angle et promesse de la conférence

### Angle privilégié

**Comment travailler avec un LLM pour résoudre un problème d’ingénierie : du Sudoku à un moteur CSP événementiel.**

La conférence articulerait deux niveaux :
- **niveau technique :** abstraction CSP, propagation événementielle, architecture et implémentation ;
- **niveau méta :** collaboration avec les LLM, exploration des alternatives, choix humains et validation.

### Promesse provisoire au public

« À partir d’un problème que tout le monde comprend, nous allons chercher une abstraction générique, explorer plusieurs architectures avec des LLM, construire un solveur événementiel et examiner ce que cette démarche change dans le travail du développeur. »

### Titres de travail

- *Du Sudoku au CSP : concevoir un solveur événementiel avec l’aide des LLM*
- *Sudoku, CSP et LLM : une enquête architecturale*
- *Un Sudoku, deux LLM et une architecture événementielle*
- *De la grille à l’abstraction : construire un solveur avec l’IA*
- *L’IA comme partenaire de conception : du Sudoku à un moteur générique de contraintes*

## 7. Fil narratif possible

1. **Le problème concret :** Sudoku et difficulté de construire une résolution.
2. **La recherche d’abstraction :** variables, domaines, contraintes, CSP ; jeu de la vie comme analogie de réflexion, sans affirmer d’équivalence formelle.
3. **L’exploration architecturale :** alternatives discutées avec les LLM, compromis et choix.
4. **L’implémentation :** propagation événementielle, worklist, recherche, tests.
5. **Le transfert :** autre langage et/ou autre modèle CSP.
6. **Le retour méta :** ce que la démarche révèle sur la collaboration développeur–LLM et sur la validation.
7. **La piste épistémique :** rendre visuellement distinguables les affirmations sourcées, connaissances générales, déductions, hypothèses et propositions à vérifier.

La catégorisation épistémique et les démonstrations de transfert sont des pistes à évaluer, pas des éléments dont la présence dans le talk est déjà arrêtée.

## 8. Les trois livrables de référence

Le projet est organisé en trois documents principaux :

1. **Document technique — solveur CSP événementiel**  
   Détaille le problème technique, les modèles, architectures, options d’implémentation et étapes de réalisation.

2. **Document méthodologique — réflexion sur le travail avec les LLM**  
   Explore la démarche de conception assistée, le rôle des LLM, la séparation entre modèle, architecture, implémentation et validation, ainsi que la catégorisation épistémique.

3. **Document narratif — préparation de la conférence**  
   Transforme l’expérience technique et méthodologique en un sujet communicable : promesse, public, fil narratif, plan, titres, démonstrations et questions ouvertes.

Le présent dossier est une **vue générale de cadrage** reliant ces trois livrables ; il ne remplace aucun d’eux.

## 9. Questions encore ouvertes

- Quel public et quelle durée viser ?
- Jusqu’où aller dans la théorie du CSP ?
- Quelle place exacte donner à l’analogie avec le jeu de la vie ?
- Quelle architecture événementielle sera réellement implémentée et testée ?
- Quel second langage serait pertinent pour la démonstration ?
- Quel mini-problème CSP permettrait de montrer la réutilisation sans faire exploser le périmètre ?
- La catégorisation épistémique est-elle une partie du talk ou un thème distinct ?
- Quelles étapes concrètes de la collaboration avec les LLM illustrent le mieux les bénéfices, limites et erreurs ?

## 10. Résumé en une phrase

Le projet consiste à **partir du Sudoku pour construire et valider un moteur CSP événementiel, puis utiliser cette expérience comme étude de cas d’une démarche de conception et de résolution de problèmes avec les LLM — avec, en complément, l’exploration du transfert vers d’autres langages ou problèmes et d’une représentation explicite des statuts épistémiques.**

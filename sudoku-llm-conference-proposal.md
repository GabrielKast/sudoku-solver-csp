# Proposition de conférence — travailler avec les LLM pour résoudre un problème : du Sudoku au CSP événementiel

**Statut :** proposition narrative en cours d’exploration  
**Angle privilégié :** méta — démarche de conception et de résolution assistée par LLM  
**Cas technique :** solveur générique de CSP, illustré par le Sudoku et une propagation événementielle.

## 1. Intention

Présenter une expérience d’ingénierie dans laquelle un problème familier — résoudre un Sudoku — sert de fil conducteur pour montrer comment travailler avec des LLM : recherche d’abstraction, exploration d’architectures, implémentation, validation et transfert.

La conférence ne se réduit pas à « un LLM a écrit du code ». Elle porte sur la façon de collaborer avec les modèles tout en gardant la responsabilité des décisions et de la vérification.

## 2. Hypothèse narrative centrale

**Hypothèse de travail :** avec les LLM, le développeur peut déléguer une partie de l’exploration des solutions et consacrer davantage d’efforts à la formulation du problème, à la comparaison des alternatives, aux arbitrages et à la validation.

Cette hypothèse doit être présentée comme une réflexion issue du cas d’étude, non comme une loi universelle opposant le développement « avant » et « après » les LLM.

## 3. Fil narratif proposé

### Acte I — Un problème simple en apparence
- Présenter le Sudoku : règles faciles à comprendre, résolution non triviale.
- Décrire les approches intuitives et leurs limites.
- Poser la question : comment éviter de construire un solveur exclusivement spécifique au Sudoku ?

### Acte II — Trouver l’abstraction
- Explorer le problème en termes de variables, domaines et contraintes.
- Arriver au CSP (Constraint Satisfaction Problem).
- Évoquer le jeu de la vie comme analogie de réflexion sur cellules, états et interactions locales.
- Préciser qu’il s’agit d’une analogie, pas d’une équivalence formelle établie sans preuve.

### Acte III — Explorer les architectures avec les LLM
- Demander des alternatives et les confronter.
- Examiner propagation globale, worklist événementielle, historique, copie d’état par branche, trail ou approche agents.
- Séparer modèle, propagateurs, scheduler et recherche.
- Montrer que l’architecture retenue est une décision argumentée, pas un choix magique du LLM.

### Acte IV — Implémenter le solveur événementiel
- Réduction d’un domaine et événement associé.
- Activation des propagateurs dépendants.
- Worklist jusqu’au point fixe ou à la contradiction.
- Recherche et branches de décision.
- Implémentation de référence en Elixir.
- Démonstration du fonctionnement et des tests.

### Acte V — Deux effets « waouh » possibles

#### Effet waouh 1 : changer de langage
À partir des documents générés (modèle, architecture, décisions, invariants, tests), demander à un LLM de reconstruire le solveur dans un autre langage.

Objectif de démonstration :
- le modèle conceptuel demeure ;
- la documentation sert d’entrée à la reconstruction ;
- les tests vérifient la conformité.

**Réserve :** une traduction/reconstruction n’est pas réputée correcte avant validation.

#### Effet waouh 2 : changer de problème
Réutiliser le moteur CSP pour un second modèle concret, par exemple un petit planning d’équipe :
- variables : affectations de personnes à des créneaux ;
- domaines : créneaux ou postes admissibles ;
- contraintes : disponibilité, compétence, repos ou couverture minimale.

Commencer par un cas jouet. Le planning infirmier hospitalier est un exemple motivant, mais un planning réel comporte des contraintes métier et des objectifs d’optimisation bien plus complexes.

**Statut : piste exploratoire, faisabilité à valider.**

### Acte VI — Le méta : une discipline de travail avec les LLM
- Formuler précisément les questions.
- Maintenir une séparation entre modèle, architecture et code.
- Demander des alternatives, pas seulement une réponse unique.
- Exiger les raisons, compromis et hypothèses.
- Valider les propositions avec sources, tests et invariants.
- Conserver les documents comme mémoire du projet et artefacts réutilisables.

## 4. Piste transversale : rendre visibles les statuts épistémiques

À intégrer éventuellement à la conférence, comme outil de travail et mini-démonstration.

| Étiquette | Sens |
|---|---|
| **Établi / sourcé** | Affirmation soutenue par une source identifiable consultée |
| **Connaissance générale** | Connaissance non vérifiée par une source dans l’échange |
| **Déduction** | Conclusion tirée d’éléments ou de prémisses explicites |
| **Hypothèse** | Proposition à examiner ou à tester |
| **Proposition originale — à vérifier** | Idée construite dans l’échange sans référence spécifique identifiée |

L’intérêt potentiel est de rendre visible la différence entre documentation, savoir général, raisonnement et spéculation. L’affichage coloré peut faciliter le repérage, mais ne garantit ni la fiabilité de la source ni la validité de l’argument.

**Question de programmation :** cette catégorisation est-elle un élément distinctif de la conférence, un outil transversal présenté brièvement, ou un sujet autonome à garder pour une autre intervention ?

## 5. Titres possibles

- **Du Sudoku au CSP : concevoir un solveur événementiel avec l’aide des LLM**
- **Sudoku, CSP et LLM : une enquête architecturale**
- **Un Sudoku, deux LLM et une architecture événementielle**
- **De la grille à l’abstraction : construire un solveur avec l’IA**
- **L’IA comme partenaire de conception : du Sudoku à un moteur générique de contraintes**

## 6. Promesse au public

« À partir d’un problème que tout le monde comprend, nous allons chercher une abstraction générique, explorer plusieurs architectures avec des LLM, construire un solveur événementiel et examiner ce que cette démarche change dans le travail du développeur. »

## 7. Démonstrations possibles

1. Résoudre une grille avec le solveur CSP.
2. Montrer les réductions de domaines et la propagation événementielle.
3. Montrer quelques alternatives d’architecture explorées et les raisons du choix.
4. Fournir les documents de conception à un LLM pour produire une seconde implémentation dans un autre langage.
5. Modifier le modèle pour un mini-problème de planning.

Il est préférable de sélectionner une ou deux démonstrations robustes plutôt que de promettre toutes les étapes en direct.

## 8. Points à approfondir avant de finaliser le talk

- Public cible et niveau de technicité.
- Durée (par exemple 30, 45 ou 60 minutes).
- Langage secondaire pour la démonstration de transfert.
- Architecture et résultats réels du solveur.
- Définition d’un mini-CSP de planning faisable.
- Place exacte du jeu de la vie dans la narration.
- Place de la catégorisation épistémique et de son affichage coloré.
- Exemples documentés de décisions où les LLM ont aidé, induit en erreur ou ouvert une alternative utile.
- Références scientifiques et limites des affirmations.

## 9. Structure courte indicative (45 minutes)

- 5 min — Sudoku et problème initial
- 7 min — Abstraction vers le CSP
- 10 min — Exploration des architectures avec les LLM
- 10 min — Architecture événementielle et démonstration
- 8 min — Transfert vers un autre langage ou un autre modèle
- 5 min — Méthode, validation, statuts épistémiques et conclusion

Cette répartition est indicative ; les démonstrations peuvent modifier le rythme.

## 10. Conclusion envisagée

« Nous avons commencé par une grille de Sudoku. Le résultat le plus intéressant n’est pas seulement le solveur : c’est la démarche qui nous a permis de formuler le problème, d’explorer les abstractions et les architectures avec les LLM, puis de valider une solution et d’envisager son transfert. »

## 11. Références initiales à explorer

- Zamfirescu-Pereira et al., **“Beyond Code Generation: LLM-supported Exploration of the Program Design Space”**, CHI 2025. https://doi.org/10.1145/3706598.3714154
- Cervantes, Kazman, Cai, **“An LLM-assisted approach to designing software architectures using ADD”**, arXiv (2025). https://arxiv.org/abs/2506.22688
- Jahić & Sami, **“State of Practice: LLMs in Software Engineering and Software Architecture”**, ICSA-C 2024. https://doi.org/10.1109/ICSA-C63560.2024.00059
- **“Architecture Exploration and Reflection Meet LLM-based Agents”**, ICSA-C 2025. https://doi.org/10.1109/ICSA-C65153.2025.00015

Ces références servent de point de départ bibliographique ; elles ne prouvent pas à elles seules les hypothèses propres à cette conférence.

# Réflexion méthodologique — travailler avec des LLM pour résoudre un problème d’ingénierie

**Statut : document de réflexion évolutif**  
**Projet de référence :** conception d’un solveur CSP pour Sudoku, avec une architecture de propagation événementielle.

## 1. Question centrale

Comment travailler avec un ou plusieurs LLM pour résoudre un problème d’ingénierie, depuis sa formulation et la recherche d’abstraction jusqu’aux choix d’architecture, à l’implémentation et à la validation ?

L’hypothèse exploratoire est que les LLM peuvent déplacer une partie du travail du développeur : au lieu d’explorer seul l’espace des solutions, le développeur peut faire générer, comparer et critiquer plusieurs alternatives, puis décider et vérifier.

> **Hypothèse de travail — à évaluer :** les LLM peuvent élargir l’exploration de l’espace de conception, tandis que le développeur conserve la responsabilité de la formulation du problème, des arbitrages et de la validation.

Ce n’est pas une affirmation universelle sur la manière de développer « avant » et « après » les LLM ; c’est une piste à examiner à travers le cas d’étude.

## 2. Cas d’étude : du Sudoku à un solveur générique

Le projet technique constitue un terrain concret :
1. Partir d’un Sudoku, domaine familier et aux règles simples.
2. Chercher une abstraction qui dépasse le jeu : le Constraint Satisfaction Problem (CSP).
3. Distinguer modèle du problème, propagation, recherche et stratégie d’implémentation.
4. Explorer l’architecture événementielle : réduction de domaine, événement, propagateurs concernés, worklist et point fixe.
5. Implémenter et tester le moteur.
6. Évaluer la possibilité de réutiliser le moteur pour un autre problème CSP, par exemple un petit planning d’équipe.

Le jeu de la vie peut apparaître comme une analogie exploratoire autour des cellules, états et interactions locales. Il ne faut pas affirmer une équivalence formelle avec le Sudoku sans la définir et la démontrer.

## 3. Rôle des LLM dans la démarche

Les LLM peuvent être sollicités pour :
- clarifier le problème et reformuler les exigences ;
- proposer des abstractions candidates ;
- explorer plusieurs architectures ;
- expliciter avantages, coûts, risques et hypothèses ;
- rechercher et résumer des références scientifiques ;
- challenger les choix et détecter des incohérences ;
- produire des spécifications, plans d’implémentation et tests ;
- aider à reconstruire une implémentation dans un autre langage à partir des documents de conception.

Les LLM ne doivent pas être considérés comme l’autorité finale. Les propositions doivent être confrontées aux sources, aux invariants, aux tests et aux résultats d’exécution.

## 4. Séparation des responsabilités

Une séparation à préserver dans le workflow :

- **Problème / modèle :** définition précise des variables, domaines et contraintes.
- **Conception :** alternatives architecturales, compromis, décision motivée.
- **LLM :** exploration, critique, rédaction, assistance.
- **Implémentation :** code exécutable et explicite.
- **Validation :** tests, propriétés, benchmarks, références et inspection humaine.
- **Documentation :** conservation des décisions, raisons, hypothèses et points non résolus.

La documentation devient un artefact de conception réutilisable, pas uniquement une description a posteriori du code.

## 5. Catégorisation épistémique et représentation visuelle

### Idée

Distinguer explicitement les statuts des affirmations produites pendant le dialogue. La catégorisation peut être affichée en tête de proposition, avec un libellé et une couleur.

| Catégorie | Signification | Discipline |
|---|---|---|
| **Établi / sourcé** | Affirmation appuyée par une source identifiable consultée | Fournir une référence qui soutient réellement l’affirmation |
| **Connaissance générale** | Connaissance du modèle ou savoir général, non vérifié dans l’échange | Ne pas la présenter comme une source consultée |
| **Déduction** | Conclusion tirée explicitement de prémisses ou d’éléments précédents | Rendre le lien de raisonnement compréhensible |
| **Hypothèse** | Proposition plausible qui reste à tester ou confirmer | Indiquer ce qui permettrait de la vérifier |
| **Proposition originale — à vérifier** | Construction proposée dans l’échange, sans publication ou référence spécifique identifiée | Ne pas prétendre à une nouveauté absolue ; signaler que la recherche de références reste à faire |

### Valeur possible

**Hypothèse :** la visualisation de ces statuts ne serait pas un simple embellissement. Elle pourrait aider le lecteur à calibrer sa confiance, repérer ce qui doit être vérifié et différencier une source, une inférence et une proposition générée.

Cette idée pourrait être :
- un outil de travail utilisé tout au long du projet ;
- une partie du narratif de conférence ;
- ou une piste de conférence distincte si elle devient assez riche.

### Limites à garder en tête

- Une étiquette « établi / sourcé » ne garantit pas que la source soit fiable ou correctement interprétée.
- Une déduction peut être invalide malgré son étiquette.
- Une proposition dite « originale » n’est pas nécessairement nouvelle dans la littérature.
- Les catégories sont une discipline de présentation et de vérification, pas une preuve automatique.

## 6. Expériences possibles pour éprouver la méthode

1. Comparer plusieurs architectures candidates pour le solveur CSP.
2. Documenter les décisions et leurs justifications.
3. Implémenter l’architecture retenue, vérifier ses invariants et ses tests.
4. Demander à un LLM de produire une implémentation dans un second langage à partir des documents, puis vérifier sa conformité.
5. Remplacer le modèle Sudoku par un petit problème de planning (variables, domaines, contraintes métier), sans prétendre traiter un planning hospitalier réel.
6. Observer quels statuts épistémiques sont les plus utiles en pratique, et où la catégorisation échoue.

## 7. Questions ouvertes

- Les LLM élargissent-ils effectivement l’espace des alternatives considérées, ou orientent-ils vers des solutions familières ?
- Comment comparer les propositions : simplicité, correctitude, maintenabilité, performance, idiomaticité du langage ?
- Quel niveau de documentation est nécessaire pour reconstruire une implémentation fidèle dans un autre langage ?
- Le moteur CSP peut-il être suffisamment générique pour un deuxième cas d’usage sans devenir trop abstrait ?
- La catégorisation visuelle améliore-t-elle réellement la qualité de lecture et de vérification ?
- Comment distinguer une proposition plausible d’une proposition validée ?

## 8. Références de recherche initiales

Ces références sont des pistes bibliographiques sur la conception et l’exploration assistées par LLM ; elles ne démontrent pas à elles seules les hypothèses spécifiques du projet.

- Zamfirescu-Pereira et al., **“Beyond Code Generation: LLM-supported Exploration of the Program Design Space”**, CHI 2025. https://doi.org/10.1145/3706598.3714154
- Cervantes, Kazman, Cai, **“An LLM-assisted approach to designing software architectures using ADD”**, arXiv (2025). https://arxiv.org/abs/2506.22688
- Jahić & Sami, **“State of Practice: LLMs in Software Engineering and Software Architecture”**, ICSA-C 2024. https://doi.org/10.1109/ICSA-C63560.2024.00059
- “Architecture Exploration and Reflection Meet LLM-based Agents”, ICSA-C 2025. https://doi.org/10.1109/ICSA-C65153.2025.00015

## 9. Position provisoire

Le projet Sudoku est le cas technique. La réflexion méthodologique porte sur la manière dont un développeur utilise les LLM pour formuler, abstraire, explorer, décider et valider. La catégorisation épistémique — avec sa représentation visuelle — est une piste transversale à conserver et à éprouver, sans présumer qu’elle deviendra forcément un axe majeur.

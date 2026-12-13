# Brief de recherche et prompt de conception

## Moteur générique de résolution de CSP événementiel --- Sudoku comme cas d'étude

**Version :** 1.0\
**Langue de travail demandée au LLM destinataire :** français\
**Technologie envisagée :** Elixir, sans en faire une exigence de
l'abstraction\
**Nature du document :** synthèse du contexte discuté, éléments
documentés, propositions à examiner et prompt réutilisable

------------------------------------------------------------------------

# 1. Objet du document

Ce document doit être fourni à un autre LLM ou à une API afin qu'il
produise **une ou plusieurs représentations abstraites, spécifications
fonctionnelles et/ou spécifications techniques** d'un moteur de
résolution de problèmes de satisfaction de contraintes (*Constraint
Satisfaction Problem*, CSP).

Le but n'est pas encore de coder le solveur ni d'implémenter des
techniques Sudoku avancées. La priorité est de définir un **moteur CSP
générique**, avec une architecture de propagation événementielle. Le
Sudoku 9×9 servira de cas d'exemple concret pour illustrer le modèle,
les domaines, les contraintes, les événements et la recherche.

Le moteur devrait, à terme, pouvoir traiter d'autres CSP (par exemple
coloration de graphe, N-Reines, emploi du temps, Futoshiki, KenKen),
sans que son noyau connaisse la sémantique du Sudoku.

## Objectifs précis

1.  Définir proprement le modèle abstrait d'un CSP.
2.  Séparer le modèle du problème, les propagateurs, l'ordonnanceur de
    propagation, le moteur de recherche et les stratégies.
3.  Étudier une propagation événementielle incrémentale : lorsqu'un
    domaine change, seuls les propagateurs concernés sont réveillés.
4.  Distinguer strictement les **décisions/hypothèses de recherche** des
    **événements de propagation**.
5.  Étudier plusieurs représentations d'état et stratégies de
    restauration : immutabilité/copie logique, trail, éventuellement
    recomputation.
6.  Produire plusieurs architectures possibles, avec leurs avantages,
    limites, invariants et coûts.
7.  Formuler une spécification testable, sans imposer prématurément un
    choix de conception.
8.  Proposer une voie de développement incrémentale en Elixir, tout en
    gardant les concepts CSP indépendants du langage.

------------------------------------------------------------------------

# 2. Convention épistémique à respecter

Le LLM destinataire doit signaler le statut de chaque affirmation
importante :

-   **\[Établi / sourcé\]** : appuyé par une référence identifiable
    effectivement consultée. Dire ce que la source soutient réellement.
-   **\[Connaissance générale\]** : élément connu, mais non vérifié dans
    la recherche menée pour cette réponse.
-   **\[Déduction\]** : conclusion tirée d'éléments et d'un raisonnement
    explicité.
-   **\[Hypothèse\]** : possibilité plausible qui reste à tester.
-   **\[Proposition originale --- à vérifier\]** : architecture ou idée
    construite dans la réponse, sans publication précise identifiée.

Ne pas prétendre qu'une proposition est inédite au sens absolu. Dire
plutôt qu'aucune référence pertinente n'a été identifiée ou vérifiée. Ne
pas utiliser une citation pour donner une caution à une idée que le
papier ne démontre pas.

------------------------------------------------------------------------

# 3. Formalisation générique d'un CSP

## 3.1 Définition

Un CSP à domaines finis peut être présenté comme :

\[ P = (X, D, C) \]

-   \(X\) : ensemble des variables.
-   \(D\) : domaines de valeurs admissibles pour chaque variable.
-   \(C\) : ensemble des contraintes sur les variables.

Une affectation associe une valeur à une variable. Une solution est une
affectation complète qui satisfait toutes les contraintes. Selon
l'objectif, le solveur peut chercher une solution, plusieurs solutions,
ou déterminer qu'aucune solution n'existe.

Le noyau ne doit pas confondre : - la **définition déclarative du
problème** ; - l'**état courant de recherche** (domaines éventuellement
réduits) ; - les **mécanismes de propagation** ; - les **décisions de
recherche** ; - la **politique d'exploration**.

## 3.2 Variables et domaines

Chaque variable possède un identifiant opaque et un domaine fini. Le
moteur générique ne doit pas dépendre du fait qu'une variable représente
une cellule Sudoku.

Exemple Sudoku : - variable `{:cell, row, col}` ; - domaine initial
d'une cellule vide : `{1,2,3,4,5,6,7,8,9}` ; - domaine d'une cellule
préremplie par 5 : `{5}`.

Représentations de domaines envisageables : - `MapSet` ou ensembles
immuables ; - listes triées ; - bitsets (efficaces pour petits domaines
entiers) ; - abstraction `Domain` offrant opérations de cardinalité,
intersection, suppression, singleton, vide, etc.

Le document de conception doit comparer ces options sans supposer que la
représentation optimale est déjà connue.

## 3.3 Contraintes

Une contrainte porte sur une ou plusieurs variables et définit les
tuples admissibles. Exemples génériques : - égalité / inégalité ; -
relation binaire ; - somme cible ; - `AllDifferent` ; - contraintes
globales ou spécialisées.

Une contrainte peut être décrite déclarativement et associée à un ou
plusieurs **propagateurs** exécutables.

## 3.4 Sudoku comme exemple de modélisation CSP

Pour un Sudoku 9×9 classique : - 81 variables, une par cellule ; -
domaine `1..9` pour chaque cellule vide ; singleton pour une donnée ; -
27 contraintes `AllDifferent` : 9 lignes, 9 colonnes, 9 blocs 3×3.

Une contrainte `AllDifferent` impose que toutes les variables de son
scope prennent des valeurs distinctes.

Ce modèle exprime les règles. Il ne prescrit pas à lui seul l'algorithme
de résolution.

------------------------------------------------------------------------

# 4. Propagation : concept central

## 4.1 Propagateur

Un propagateur est un composant associé à une contrainte (ou à une
représentation de cette contrainte) qui examine les domaines des
variables concernées et supprime des valeurs qui ne sont pas supportées
selon le niveau de consistance qu'il applique.

Un propagateur doit, au minimum, avoir une sémantique définie : - lire
les domaines du scope ; - effectuer une réduction de domaine (ou n'en
effectuer aucune) ; - détecter un domaine vide / une contradiction ; -
indiquer quelles variables ont changé, ou laisser le moteur détecter les
changements ; - respecter la correction : ne pas éliminer une valeur
appartenant à une solution du CSP.

La force de propagation dépend de l'algorithme et de la consistance
choisie. Une propagation locale peut atteindre un point fixe sans
résoudre le CSP globalement ; la recherche reste nécessaire.

## 4.2 Queue de propagation événementielle (worklist)

La queue standard de propagation **ne doit pas être une liste
d'hypothèses ni l'historique complet des décisions**. Elle contient des
propagateurs (ou des tâches de révision) à réexaminer.

Schéma classique : 1. Initialiser la queue avec les propagateurs
applicables. 2. Retirer un propagateur de la queue. 3. L'exécuter sur
l'état courant. 4. Si un ou plusieurs domaines changent, identifier les
propagateurs dépendant de ces variables. 5. Les ajouter à la queue s'ils
ne sont pas déjà planifiés. 6. Continuer jusqu'à queue vide (point fixe)
ou contradiction.

La queue vide signifie qu'aucun propagateur planifié ne peut encore
réduire les domaines selon son niveau de consistance. Cela ne garantit
pas une solution complète.

## 4.3 Graphe de dépendances

Représentation possible en graphe biparti : - nœuds variables ; - nœuds
propagateurs/contraintes ; - arêtes indiquant qu'un propagateur dépend
du domaine d'une variable.

Quand le domaine d'une variable est réduit, le scheduler réveille les
propagateurs concernés, généralement en excluant celui qui vient de
produire le changement si la sémantique le permet (à préciser).

Pour un Sudoku, une cellule appartient à une contrainte de ligne, une de
colonne et une de bloc. Mais le noyau doit généraliser cette dépendance
à n'importe quel CSP.

## 4.4 AC-3 comme exemple

AC-3 est une méthode connue de propagation de consistance d'arc pour CSP
à contraintes binaires. Sa worklist contient des arcs à réviser,
typiquement ((X_i,X_j)), plutôt que des hypothèses ou des historiques
d'événements. Si le domaine de (X_i) est modifié, les arcs voisins
concernés sont réinsérés.

Pour Sudoku, une modélisation par contraintes binaires `Xi != Xj` entre
cellules peers permet AC-3. Cependant, 27 contraintes globales
`AllDifferent` et une propagation de type GAC sur ces contraintes
constituent une autre modélisation/stratégie, souvent plus expressive.
Le document doit expliciter que ces approches ne sont pas identiques.

------------------------------------------------------------------------

# 5. Hypothèses de recherche versus événements de propagation

Cette distinction est essentielle et doit être explicitée dans toutes
les propositions.

## 5.1 Décision / hypothèse

Une décision est prise par le moteur de recherche pour créer une branche
:

``` text
Decision: assign(X1, 3)
```

Dans Sudoku, cela pourrait correspondre à essayer le chiffre 3 dans une
cellule dont le domaine est `{3,5}`.

La décision réduit le domaine de la variable à `{3}` et déclenche la
propagation.

## 5.2 Événement de propagation

Un événement représente une conséquence ou un changement d'état, par
exemple :

``` text
DomainReduced(X2, old_domain={1,2,4}, new_domain={1,2})
```

Cet événement réveille les propagateurs dépendant de `X2`. Il ne
représente pas une hypothèse alternative.

Types d'événements conceptuels envisageables : -
`DomainChanged(variable, old, new)` ; - `ValueRemoved(variable, value)`
; - `DomainBecameSingleton(variable, value)` ; -
`Contradiction(variable/constraint, reason)` ; - éventuellement des
événements internes au scheduler tels que `PropagatorScheduled`.

L'architecture devra choisir une granularité et discuter ses effets sur
le coût et la complexité. Un événement de domaine complet est moins
granulaire ; un événement par valeur supprimée peut mieux cibler, mais
générer davantage de messages.

## 5.3 Recherche et propagation en deux niveaux

Flux logique recommandé comme point de comparaison :

``` text
Search:
  choisir variable et valeur
  créer une branche / poser une décision
  Propagation:
    queue de propagateurs
    exécution jusqu'au point fixe ou contradiction
  si contradiction:
    abandonner branche / backtrack
  si solution complète:
    enregistrer solution
  sinon:
    choisir nouvelle décision
```

Le prompt doit demander au LLM de préserver cette séparation même s'il
explore des architectures différentes.

------------------------------------------------------------------------

# 6. Architectures à comparer

Le LLM doit proposer au moins trois architectures, puis éventuellement
une quatrième, sans conclure prématurément.

## Architecture A --- Solveur fonctionnel simple, propagation par balayage

**\[Proposition d'architecture\]**

-   État CSP immuable (variables/domaines).
-   Propagateurs purs.
-   Le moteur réexécute les propagateurs en balayage jusqu'au point
    fixe.
-   Recherche/backtracking crée des états logiquement distincts.
-   Heuristique MRV possible.

Avantages : - simplicité, transparence, tests faciles ; - bonne première
implémentation en Elixir ; - pas de scheduler ni de graphe de
dépendances à introduire immédiatement.

Limites : - réexécute des propagateurs qui n'ont pas été affectés ; -
inefficace potentiellement sur les CSP volumineux.

## Architecture B --- Propagation événementielle incrémentale, worklist centrale

**\[Architecture conforme aux modèles usuels de propagation CSP\]**

-   État des domaines central (ou un objet d'état logique).
-   Graphe des dépendances variables ↔ propagateurs.
-   Queue/worklist de propagateurs à réveiller.
-   Scheduler central.
-   Les propagateurs sont des fonctions/composants qui lisent et
    réduisent les domaines.
-   Chaque changement de domaine réveille les propagateurs dépendants.
-   Point fixe quand la queue est vide.

Avantages : - évite des recalculs non pertinents ; - propagation
incrémentale ; - contrôle clair de l'ordonnancement ; - convient à une
architecture générique.

Questions de conception : - queue FIFO, priorité ou autre ; -
déduplication des propagateurs planifiés ; - événement de domaine réduit
versus valeur retirée ; - gestion des changements effectués par
propagateur ; - sémantique de l'échec ; - réinitialisation de la queue
lors du backtracking.

## Architecture C --- Modèle déclaratif + compilation/instanciation vers un graphe

**\[Proposition d'architecture inspirée de la séparation
modèle/exécution\]**

-   API ou DSL décrivant variables, domaines et contraintes.
-   Phase d'instanciation ou de compilation.
-   Construction du graphe de dépendances et association des
    propagateurs.
-   Moteur événementiel de l'architecture B.
-   Recherche au-dessus du moteur.

Avantages : - séparation forte entre définition de problème et exécution
; - possibilité de construire des problèmes CSP différents ; -
possibilité de DSL Elixir agréable.

Limites : - plus de composants, abstraction et validation à définir ; -
DSL n'est pas une priorité pour un prototype du noyau.

Exemple d'API illustrative, non compilable à ce stade :

``` elixir
CSP.model do
  x1 in 1..3
  x2 in 1..3
  x3 in 1..3

  x1 != x2
  x2 != x3
  x1 < x3
end
```

Le LLM doit indiquer que cette syntaxe est une esquisse et ne pas la
présenter comme une API existante.

## Architecture D --- Variables/cellules et contraintes comme processus/agents

**\[Proposition originale à évaluer, pas architecture CSP canonique
présupposée\]**

-   Processus par variable et/ou contrainte.
-   Échange de messages.
-   Chaque agent pourrait détenir un domaine ou traiter les événements.
-   Les décisions de recherche et la restauration de branche posent des
    questions de cohérence, synchronisation et état.

This is the path chosen for the first engine, for the cells only: cells
are processes, rules are not (decisions D1 and D2, 2026-12-13). The LLM
must still distinguish the use of a message queue from the use of one
BEAM process per variable.
L'événementiel ne nécessite pas automatiquement un processus
Erlang/Elixir pour chaque variable.

## Architecture E --- État mutable logique + trail

**\[Technique de restauration connue dans les solveurs\]**

-   L'état de domaines est mis à jour en place/logiquement.
-   Chaque modification est inscrite dans un trail.
-   À un point de choix, on enregistre un marqueur.
-   En cas d'échec, on restaure les modifications depuis le marqueur.

Avantages : - évite la copie complète des états à chaque branche ; -
stratégie courante dans des solveurs optimisés.

Limites : - restauration complexe et délicate ; - moins naturellement
idiomatique en Elixir pur ; - requiert de définir précisément les
structures mutables ou l'abstraction de stockage.

Le LLM doit comparer cette stratégie avec l'immutabilité/structures
persistantes d'Elixir et éviter d'affirmer que l'une est forcément plus
performante sans benchmark.

------------------------------------------------------------------------

# 7. Le problème de l'historique complet d'événements

Une architecture envisagée dans la discussion consistait à : - accumuler
une liste complète d'hypothèses/événements depuis l'état originel ; -
transmettre cette liste à chaque cellule ; - faire rejouer par chaque
cellule toutes les règles applicables ; - émettre une liste enrichie
d'une nouvelle hypothèse, ce qui conduit à explorer l'arbre.

Cette approche est potentiellement stateless/reconstructible, mais elle
risque de répéter le calcul de l'historique à chaque nœud et de
confondre hypothèses et propagations.

Le LLM doit : 1. analyser cette idée loyalement ; 2. préciser les
conditions dans lesquelles elle serait valide ; 3. comparer son coût de
replay à une queue incrémentale ; 4. ne pas l'assimiler à la worklist
standard des propagateurs ; 5. identifier éventuellement les usages où
replay/checkpoint pourrait être utile.

L'autre approche envisagée est de copier l'état courant du Sudoku/CSP à
chaque branche. En Elixir, les structures persistantes peuvent partager
des parties de structure mémoire, mais cette propriété et son intérêt
doivent être vérifiés/mesurés, pas supposés universellement.

------------------------------------------------------------------------

# 8. Recherche, backtracking et heuristiques

Le moteur doit séparer propagation et recherche.

## 8.1 Backtracking générique

Quand la propagation atteint un point fixe sans résoudre le CSP : 1.
sélectionner une variable non assignée ; 2. choisir une valeur dans son
domaine ; 3. créer une branche en imposant cette valeur ; 4. propager ;
5. en cas de contradiction, revenir au point de choix et essayer une
autre valeur.

## 8.2 Heuristiques candidates

-   **MRV / Fail-first** : choisir la variable au domaine le plus petit
    (non singleton).
-   **Degree heuristic** : départager en privilégiant la variable
    impliquant le plus de contraintes sur variables non assignées.
-   **LCV** : essayer d'abord la valeur qui contraint le moins les
    autres domaines.

Le prompt doit demander de traiter ces heuristiques comme des stratégies
interchangeables, et non de les intégrer en dur dans le noyau.

## 8.3 Restauration d'état

Comparer : - états immuables par branche ; - copie explicite de l'état
; - trail / restauration ; - recomputation/replay (si pertinent).

Décrire les implications pour la propagation queue : - queue propre à
chaque branche ; - propagateurs planifiés au moment du checkpoint ; -
événements d'une branche ne doivent pas contaminer une autre branche ; -
état de scheduler doit être restauré, vidé ou reconstruit de façon
spécifiée.

------------------------------------------------------------------------

# 9. Candidats de composants et frontières de modules Elixir

Les noms suivants sont des propositions de design, non une API prescrite
:

  -----------------------------------------------------------------------
  Module candidat                     Responsabilité
  ----------------------------------- -----------------------------------
  `CSP.Model`                         Définition du problème : variables,
                                      domaines initiaux, contraintes.

  `CSP.Variable`                      Identifiant / métadonnées de
                                      variable.

  `CSP.Domain`                        Opérations génériques sur domaines
                                      finis.

  `CSP.Constraint`                    Contrat ou description d'une
                                      contrainte.

  `CSP.Propagator`                    Contrat d'exécution pour réduire
                                      des domaines.

  `CSP.DependencyGraph`               Index variables → propagateurs
                                      dépendants.

  `CSP.Scheduler`                     Gestion de la worklist et
                                      déduplication.

  `CSP.State`                         État courant des domaines et des
                                      informations d'exécution.

  `CSP.Propagation`                   Exécution jusqu'au point fixe ou
                                      contradiction.

  `CSP.Search`                        Recherche et backtracking.

  `CSP.Heuristic`                     Sélection de variable/valeur.

  `CSP.Solver`                        API d'orchestration : solve,
                                      solutions, limites.

  `CSP.Stats`                         Nœuds, propagations, révisions,
                                      réductions de domaine, backtracks,
                                      temps.
  -----------------------------------------------------------------------

Cells are BEAM processes (decision D1, 2026-12-13). Each cell is written
in two layers: a pure calculation, tested without processes, and a thin
process that keeps the state and passes the messages. Rules are not
processes (D2).

------------------------------------------------------------------------

# 10. Contrats et invariants à spécifier

Le document final de conception doit fournir des contrats testables, par
exemple :

1.  **Domaines non vides** : un domaine vide signifie contradiction.
2.  **Monotonie de propagation** : en propagation, les domaines ne
    s'élargissent pas.
3.  **Correction** : un propagateur ne supprime pas une valeur pouvant
    appartenir à une solution compatible avec la contrainte et l'état
    courant.
4.  **Point fixe** : queue vide signifie qu'aucun propagateur planifié
    n'a de réduction supplémentaire à effectuer.
5.  **Isolation des branches** : une décision/propagation dans une
    branche ne modifie pas les autres branches.
6.  **Complétude de recherche** : sous hypothèses explicites (domaines
    finis, stratégie exhaustive, propagateurs corrects), la recherche
    explore les alternatives restantes.
7.  **Solution validée** : toute solution rendue satisfait toutes les
    contraintes du modèle.
8.  **Déterminisme éventuel** : si les ordres des variables, valeurs et
    propagateurs sont fixés, préciser si les résultats et traces sont
    reproductibles.
9.  **Termination** : la propagation termine si les domaines sont finis,
    que les propagateurs sont monotones/réducteurs et que le scheduler
    évite les cycles infinis; détailler les conditions requises.
10. **API de résultat** : distinguer solution, aucune solution, limite
    de recherche atteinte, interruption et erreur de modèle.

Le LLM devra affiner ces invariants, signaler ceux qui nécessitent une
hypothèse technique et éviter les formulations trop absolues.

------------------------------------------------------------------------

# 11. Tests et validation du moteur

Le design doit prévoir des tests indépendants du Sudoku.

## Tests génériques

-   CSP satisfiable simple.
-   CSP insatisfiable.
-   CSP avec plusieurs solutions.
-   Domaine singleton.
-   Contradiction produite par propagation.
-   Propagation sans réduction (point fixe immédiat).
-   Contraintes de différentes arités.
-   Détection de modèle invalide.
-   Limite de solutions (par exemple première solution versus toutes).
-   Backtracking et isolation des branches.
-   Scheduler sans doublons ou avec politique de doublons clairement
    spécifiée.

## Tests Sudoku en tant que modèle

-   Vérifier que le modèle crée 81 variables et 27 contraintes
    `AllDifferent`.
-   Vérifier la validité des données préremplies.
-   Vérifier que toute solution produite respecte lignes, colonnes et
    blocs.
-   Puzzles satisfiables, insatisfiables, à solution unique, à solutions
    multiples.
-   Vérifier le nombre de solutions en limitant la recherche à 2 si
    l'objectif est de tester unicité.
-   Comparer le résultat à un validateur indépendant.

## Tests différentiels

Pour un même petit CSP, comparer : - propagation par balayage ; -
propagation événementielle ; - éventuellement AC-3 ou autre propagateur
de référence.

Les deux moteurs doivent préserver les mêmes solutions, même si les
domaines au point fixe peuvent différer lorsque les niveaux de
consistance ou les propagateurs diffèrent.

## Mesures

-   nombre de propagateurs exécutés ;
-   nombre de réveils ;
-   nombre de réductions de domaine / valeurs supprimées ;
-   nombre de décisions ;
-   nombre de nœuds de recherche ;
-   backtracks ;
-   temps ;
-   mémoire, si possible.

Ne pas comparer seulement le temps d'un unique puzzle. Construire un
corpus et une méthode reproductible.

------------------------------------------------------------------------

# 12. Sources et exemples de réalisations

Cette section distingue les références documentées et les dépôts
logiciels identifiés. La liste n'est pas une revue bibliographique
exhaustive de toute la littérature CSP.

## 12.1 Bittner & Oosting --- « Implementing a CSP Solver for Sudoku » (2011)

PDF :
https://dfsxpertsys.com/downloads/ARAI-Sudoku-CSP-Bittner-Oosting2011.pdf

Le papier présente la formalisation CSP du Sudoku, un framework de
backtracking générique et l'intégration de propagateurs génériques et
spécialisés Sudoku. Il s'agit d'un solveur focalisé Sudoku, et non d'un
moteur événementiel générique identique à l'architecture recherchée.

À utiliser comme source d'exemple pour : - CSP : variables, domaines,
contraintes ; - backtracking ; - techniques de propagation ; -
application au Sudoku.

Ne pas prétendre que le papier décrit un agent/processus par cellule ou
l'architecture event-driven proposée ici.

## 12.2 Lakret/csp --- moteur CSP en Elixir

GitHub : https://github.com/Lakret/csp

Description du dépôt : - contraintes sous forme de structs et fonctions
prédicats ; - domaines sous forme de listes ; - backtracking avec AC-3
; - sélection de variable naïve, MRV ou personnalisée ; - min-conflicts
et tabu search ; - exemples N-Reines, coloration de graphe, Sudoku et
Squares.

C'est une implémentation concrète d'un moteur CSP Elixir. Sa présence ne
prouve pas qu'elle adopte exactement la worklist/event scheduler décrite
dans le présent brief. Le LLM devra inspecter le code ou la
documentation si cette question est centrale.

## 12.3 mguenther/csp-solver-scala

GitHub : https://github.com/mguenther/csp-solver-scala

Framework CSP à domaines finis en Scala, avec Sudoku en exemple. Le
dépôt décrit Sudoku comme 81 variables, 27 `AllDiff` (lignes, colonnes,
grilles).

## 12.4 mkbabb/csp-solver (Rust)

GitHub : https://github.com/mkbabb/csp-solver

Moteur CSP Rust réutilisé pour Sudoku et plusieurs autres jeux
(Futoshiki, Thermo, Killer, KenKen). La documentation du dépôt mentionne
des domaines bitset, AC-3/worklist, GAC `AllDifferent`, et backtracking
dans un noyau de recherche. C'est une réalisation moderne concrète qui
peut inspirer l'étude de la séparation moteur/problèmes et des
propagateurs.

Attention : les informations de dépôt sont évolutives. Vérifier la
version, le commit et les docs au moment de l'étude.

## 12.5 Références de concepts à rechercher/consulter

Le LLM doit vérifier et référencer précisément, lorsque possible : -
Mackworth (1977), travaux fondateurs sur la consistance et la
propagation de contraintes. - AC-3 et les algorithmes de consistance
d'arc. - Régin (1994), filtrage de la contrainte globale `AllDifferent`
par consistance généralisée. - Concepts de propagateurs,
worklist/scheduler et propagation incrémentale dans les solveurs CP (par
exemple Choco, Gecode). - Techniques de restauration d'état par trail
dans les solveurs CSP/CP. - Architecture réactive à événements pour CSP,
sans l'assimiler automatiquement à une architecture BEAM distribuée.

Le LLM doit vérifier les références bibliographiques exactes plutôt que
fabriquer titres, dates ou citations.

------------------------------------------------------------------------

# 13. Questions de conception ouvertes à faire traiter

Le LLM doit comparer, argumenter et laisser explicites les décisions non
tranchées :

1.  **Worklist** : FIFO, priorité, ou stratégie configurable ? Quel
    effet sur reproductibilité et performance ?
2.  **Granularité d'événement** : changement de domaine, valeur
    supprimée, singleton, ou combinaison ?
3.  **Source de vérité** : état central des domaines ou stockage
    distribué entre agents ?
4.  **Propagateur** : fonction pure recevant un snapshot, composant avec
    état interne, ou contrat hybride ?
5.  **Scheduler** : déduplication des propagateurs, gestion des
    priorités, conditions de réveil.
6.  **Dépendances** : graphe construit à l'instanciation, statique, ou
    dynamique ?
7.  **Niveaux de consistance** : propagation binaire AC-3, forward
    checking, GAC sur contraintes globales, contrats de propagateurs
    configurables.
8.  **Recherche** : DFS/backtracking, MRV, degré, LCV, stratégies
    configurables.
9.  **Restauration** : immutabilité Elixir, structures persistantes,
    trail, replay/checkpoint.
10. **Isolation du scheduler** : comment la queue est-elle clonée, vidée
    ou reconstruite lors d'un branchement ?
11. **BEAM processes**: decided, cells are processes (D1). A dropped
    branch is stopped by stopping its receiver, and its cells stop with
    it (D11). Still open: running independent branches concurrently.
12. **DSL** : utile plus tard, mais est-ce nécessaire au noyau ?
13. **API de contraintes** : relation déclarative, fonction prédicat, ou
    contrat de propagateur ?
14. **Solutions** : première solution, N solutions, toutes solutions,
    détection d'unicité.
15. **Observabilité** : traces de décisions, événements, propagateurs et
    raisons de réductions.
16. **Performances** : métriques et corpus de benchmark avant toute
    optimisation.

------------------------------------------------------------------------

# 14. Plan de développement recommandé comme hypothèse

**\[Déduction / recommandation, à confirmer par le LLM\]**

Une progression raisonnable pourrait être :

### Phase 1 --- Noyau CSP fonctionnel minimal

-   variables et domaines finis ;
-   contraintes binaires génériques ;
-   propagateurs purs ;
-   propagation par balayage jusqu'au point fixe ;
-   backtracking et MRV ;
-   tests génériques.

But : établir une sémantique fiable, sans optimiser prématurément.

### Phase 2 --- Propagation événementielle incrémentale

-   index de dépendances variable → propagateurs ;
-   worklist de propagation ;
-   événements de domaine ;
-   déduplication et scheduler ;
-   tests différentiels contre la Phase 1.

### Phase 3 --- Modèle Sudoku CSP

-   81 variables ;
-   27 `AllDifferent` ;
-   un ou plusieurs propagateurs `AllDifferent` (niveau de consistance
    documenté) ;
-   validateurs et corpus.

Le modèle Sudoku ne doit pas contaminer le noyau générique.

### Phase 4 --- Restauration et performance

-   comparer immutable state, structures persistantes et trail ;
-   benchmark sur corpus générique et Sudoku ;
-   profilage avant choix.

### Phase 5 --- API/DSL et extensions

-   DSL de modélisation, contraintes globales, statistiques, limites,
    sérialisation ;
-   autres exemples CSP pour vérifier la généricité.

Ce plan est un candidat, non une prescription établie.

------------------------------------------------------------------------

# 15. Prompt à transmettre à un autre LLM

Le texte suivant peut être copié tel quel dans un autre LLM/API. Il doit
produire une étude et plusieurs spécifications, pas du code de
production.

------------------------------------------------------------------------

## PROMPT

Tu es un architecte logiciel et chercheur appliqué en programmation par
contraintes (*Constraint Programming*, CSP), avec une expertise en
solveurs de domaines finis, propagation incrémentale,
recherche/backtracking et conception fonctionnelle.

### Contexte

Je souhaite concevoir un **moteur générique de résolution de CSP**. Le
Sudoku 9×9 est le cas d'exemple pour illustrer le modèle, mais le noyau
doit rester indépendant du Sudoku et pouvoir servir à d'autres CSP.

La technologie envisagée est Elixir/BEAM, mais l'architecture
conceptuelle doit être formulée indépendamment du langage. Ne présume
pas que chaque variable/cellule doit être un processus Erlang.
L'objectif prioritaire est une propagation événementielle : un
changement de domaine réveille uniquement les propagateurs concernés via
une worklist/scheduler.

Le brief qui précède contient la formalisation, les architectures
candidates, les questions ouvertes, les références initiales et la
convention épistémique. Utilise-le comme point de départ. Si tu as accès
au web, vérifie les sources et inspecte les dépôts pertinents. Distingue
clairement : - ce qui est établi et sourcé ; - ce qui vient d'une source
logicielle inspectée ; - ce qui est une déduction ; - ce qui est une
proposition originale ; - ce qui reste une hypothèse.

Ne prétends pas qu'une proposition est inédite dans la littérature sans
une recherche bibliographique qui le justifie.

### Travail demandé

Produis une étude structurée et approfondie qui aboutit à **au moins
trois propositions d'architecture distinctes** (par exemple :
fonctionnelle avec balayage; événementielle avec worklist centralisée;
modèle déclaratif compilé vers graphe de propagateurs; éventuellement
agents/processus ou trail si justifié).

Pour chaque architecture, fournis :

1.  **Résumé et diagramme** (Mermaid si utile).
2.  **Modèle de données abstrait** : CSP, variables, domaines,
    contraintes, état.
3.  **Composants et responsabilités** : propagateurs, dépendances,
    scheduler, recherche, heuristiques, restoration/backtracking.
4.  **Contrats des interfaces** : signatures abstraites/pseudocode, sans
    code de production.
5.  **Cycle de vie d'une propagation** : depuis une décision ou
    réduction de domaine jusqu'au point fixe.
6.  **Sémantique des événements** : quels événements sont émis, qui les
    consomme, quelles données sont transportées, quelle granularité.
7.  **Gestion des décisions/hypothèses** : distinguer les branches de
    recherche des événements de propagation.
8.  **État et backtracking** : immutabilité, copies logiques, structures
    persistantes, trail ou recomputation ; expliquer les trade-offs.
9.  **Correction, invariants, termination et complétude** : sous quelles
    hypothèses, sans promesses vagues.
10. **Avantages, limites, complexité de conception et risques**.
11. **Adaptation conceptuelle à Elixir** : structures de données,
    modules possibles, BEAM processes ou non, sans coder prématurément.
12. **Tests fonctionnels, tests de propriétés, tests différentiels et
    métriques**.

### Exemples obligatoires

Illustrer les architectures par le Sudoku 9×9 : - 81 variables ; -
domaines initiaux `1..9` pour les cellules vides et singletons pour les
givens ; - 27 contraintes `AllDifferent` : lignes, colonnes, blocs ; -
exemple de réduction de domaine ; - exemple d'événement qui réveille les
propagateurs dépendants ; - exemple de décision `X = v` et de
propagation, en montrant que la décision n'est pas le même objet qu'un
événement.

Illustrer aussi au moins un CSP non Sudoku (par exemple N-Reines ou
coloration de graphe) afin de prouver que le modèle reste générique.

### Analyse spécifique à mener

Compare explicitement : - le replay de l'historique complet d'hypothèses
envoyé à toutes les cellules ; - la copie/immutabilité d'un état par
branche ; - le trail/restoration ; - une worklist de propagateurs
incrémentale.

Explique si et pourquoi la queue d'événements de propagation doit
contenir les propagateurs/tâches à réexaminer, et non l'ensemble des
hypothèses depuis la racine.

Évalue les architectures par critères : simplicité, correction
vérifiable, extensibilité, coût mémoire, coût de propagation, facilité
de backtracking, compatibilité Elixir, testabilité et observabilité.
Présente un tableau comparatif.

### Livrables

Produis dans cet ordre :

A. **Synthèse des concepts CSP et de l'event-driven propagation.**\
B. **Au moins trois spécifications d'architecture alternatives**,
suffisamment concrètes pour qu'un développeur puisse ensuite en dériver
des modules et interfaces.\
C. **Un modèle de référence / architecture hybride recommandée**, mais
seulement après comparaison et avec raisons explicites.\
D. **Une spécification fonctionnelle** (objectifs, comportements,
résultats, erreurs, limites, cas d'usage).\
E. **Une spécification technique** (composants, données, interfaces,
algorithmes en pseudocode, invariants, scheduling, backtracking).\
F. **Une stratégie de test et benchmark.**\
G. **Une roadmap de réalisation par phases**, avec jalons et critères
d'acceptation.\
H. **Un registre des décisions ouvertes** (ADR candidates) et les
expériences permettant de les trancher.\
I. **Une bibliographie avec liens**, incluant les sources réellement
consultées et une annotation indiquant ce que chacune soutient.

### Contraintes de réponse

-   Réponds en français.
-   Sois exhaustif et rigoureux, mais évite la répétition.
-   Ne produis pas une implémentation complète ni du code prêt à
    compiler : le résultat attendu est une ou plusieurs représentations
    abstraites et spécifications.
-   Ne spécialise pas le moteur générique au Sudoku.
-   Ne confonds pas CSP model, domain state, propagator, propagation
    event, decision, search node et solution.
-   N'utilise pas "event-driven" comme simple synonyme de "processus
    Erlang par cellule".
-   Si un point est incertain, signale-le plutôt que de le combler par
    une affirmation non étayée.
-   Ne présente pas une intuition comme une publication, et ne présente
    pas une source comme support d'une idée qu'elle n'établit pas.
-   La proposition finale doit être utilisable comme base de travail
    d'implémentation par un développeur ou un LLM suivant.

Fin du prompt.

------------------------------------------------------------------------

# 16. Références web identifiées dans la préparation

Les liens ci-dessous sont des points de départ. Les dépôts sont des
sources évolutives ; leur état doit être revérifié avant de prendre une
décision technique.

-   Bittner & Oosting, *Implementing a CSP Solver for Sudoku* (2011),
    PDF :
    https://dfsxpertsys.com/downloads/ARAI-Sudoku-CSP-Bittner-Oosting2011.pdf
-   Lakret/csp, CSP solver en Elixir : https://github.com/Lakret/csp
-   mguenther/csp-solver-scala :
    https://github.com/mguenther/csp-solver-scala
-   mkbabb/csp-solver, CSP solver Rust :
    https://github.com/mkbabb/csp-solver
-   Abdo-Anwar/sudoku-csp-solver, AC-3 + backtracking, projet Python :
    https://github.com/Abdo-Anwar/sudoku-csp-solver
-   Jayraj69/Sudoku-csp-solver, projet pédagogique avec MRV, AC-3,
    backtracking : https://github.com/Jayraj69/Sudoku-csp-solver

**Précaution :** les dépôts GitHub cités sont des réalisations
concrètes, mais ne sont pas tous des publications évaluées par les
pairs. Ils doivent être traités comme des exemples d'implémentation, et
non comme preuves théoriques.

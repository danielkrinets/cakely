<div align="center">

<img src="../assets/icon-256.png" width="128" height="128" alt="Icône de Cakely">

# Cakely

**Découvrez ce qui remplit le disque de votre Mac — et récupérez de l’espace.**

Un analyseur d’espace disque rapide et natif pour macOS : une liste de dossiers triée, une carte de blocs et un graphique circulaire, le tout dans une seule fenêtre épurée.

[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-111?logo=apple&logoColor=white)](#configuration-requise)
[![Apple Silicon + Intel](https://img.shields.io/badge/universal-Apple_Silicon_%7C_Intel-8AB4F8)](#configuration-requise)
[![Swift](https://img.shields.io/badge/Swift-SwiftUI-F05138?logo=swift&logoColor=white)](#compiler-depuis-les-sources)
[![11 languages](https://img.shields.io/badge/languages-11-6FD3C4)](#langues)
[![Free](https://img.shields.io/badge/price-free-6FD3C4)](#)

[English](../../README.md) ·
[Русский](README.ru.md) ·
[Español](README.es.md) ·
**Français** ·
[Deutsch](README.de.md) ·
[Português](README.pt-BR.md) ·
[简体中文](README.zh-Hans.md) ·
[日本語](README.ja.md) ·
[हिन्दी](README.hi.md) ·
[العربية](README.ar.md) ·
[עברית](README.he.md)

<img src="../screenshots/blocks.png" width="860" alt="Cakely affichant une liste de dossiers et une carte de blocs">

</div>

## Pourquoi Cakely

Votre disque est plein et macOS indique « Données système : 200 Go ». Cakely analyse un disque ou n’importe quel dossier en quelques secondes et vous montre exactement où est passé l’espace — jusqu’au moindre fichier — sans onglets, sans assistants et sans offres payantes.

- **Une fenêtre, trois vues.** En haut, les dossiers triés par taille ; en bas, une **carte de blocs** ou un **graphique circulaire**. Faites glisser le séparateur pour agrandir l’une ou l’autre.
- **Un clic pour aller plus loin.** Cliquez sur un dossier de la liste, sur un bloc ou sur un secteur pour l’ouvrir. Chaque ligne affiche déjà ses éléments les plus volumineux : vous n’ouvrez presque jamais rien à l’aveugle.
- **Pas de bruit.** Des centaines de fichiers minuscules sont regroupés en un seul bloc « N autres » au lieu d’un nuage de points illisibles. Les chaînes de dossiers uniques comme `rust › target › release › deps` sont sautées automatiquement.
- **Un nettoyage sans risque.** Survolez une ligne → *Placer dans la corbeille*. Tout part dans la corbeille : vous pouvez toujours changer d’avis.
- **Ouverture instantanée la fois suivante.** La dernière analyse de chaque disque et de chaque dossier est enregistrée sur votre Mac : après un redémarrage, le résultat s’affiche aussitôt et vous ne relancez l’analyse que si vous le souhaitez.
- **Des chiffres honnêtes.** Les liens physiques sont comptés une seule fois, les fichiers fragmentés selon leur occupation réelle, les fichiers iCloud non téléchargés sont signalés, les dossiers que macOS ne nous laisse pas lire sont listés avec une indication pour en autoriser l’accès, et l’espace que personne ne voit (système, instantanés) est indiqué à part.
- **Rapide.** Un moteur d’analyse multithread basé sur `getattrlistbulk(2)` — un dossier de départ contenant des millions de fichiers en une trentaine de secondes.
- **À votre goût.** Thème clair, sombre ou identique au système, six couleurs d’accentuation, 11 langues. Pas de compte, pas de réseau, pas de télémétrie.

<div align="center">
<img src="../screenshots/pie.png" width="49%" alt="Vue en graphique circulaire">
<img src="../screenshots/light.png" width="49%" alt="Thème clair">
</div>

## Téléchargement

Cakely est **gratuit** : sans publicité, sans abonnement et sans achat intégré.

Téléchargez `Cakely.dmg` depuis la page [Releases](../../../../releases) : une seule version universelle pour Apple Silicon et Intel. Si Cakely vous a aidé à libérer de l’espace, vous pouvez soutenir son développement par un don.

## Configuration requise

- macOS 14 Sonoma ou version ultérieure
- Mac avec puce Apple ou processeur Intel (binaire universel)

## Langues

English, Русский, Español, Français, Deutsch, Português (Brasil), 简体中文, 日本語, हिन्दी, العربية, עברית.
Cakely suit la langue de votre macOS ; vous pouvez aussi en choisir une dans **Réglages → Langue**. L’arabe et l’hébreu s’affichent de droite à gauche.

Une traduction maladroite ? Modifiez [`Prototype/Sources/Localizable.xcstrings`](../../Prototype/Sources/Localizable.xcstrings) et ouvrez une pull request.

## Compiler depuis les sources

```bash
brew install xcodegen
git clone https://github.com/danielkrinets/cakely.git
cd cakely/Prototype
xcodegen generate
open CakelyPrototype.xcodeproj   # or:
xcodebuild -project CakelyPrototype.xcodeproj -scheme Cakely -configuration Debug build
```

Créer le programme d’installation universel (`Installer/Cakely.dmg`) :

```bash
pip3 install dmgbuild
./Installer/build_dmg.sh
```

## Fonctionnement

| Composant | Fichier |
|---|---|
| Moteur d’analyse — pool de threads sur `getattrlistbulk(2)`, dédoublonnage des liens physiques, tailles allouées, liens symboliques non suivis | [`Scanner.swift`](../../Prototype/Sources/Scanner.swift) |
| Modèle d’arborescence et formatage | [`Models.swift`](../../Prototype/Sources/Models.swift) |
| Analyses enregistrées — format binaire compact, compressé en LZFSE | [`ScanStore.swift`](../../Prototype/Sources/ScanStore.swift) |
| Carte de blocs — treemap « squarified », regroupement « N autres » | [`TreemapView.swift`](../../Prototype/Sources/TreemapView.swift) |
| Graphique circulaire — anneaux concentriques (sunburst) | [`SunburstView.swift`](../../Prototype/Sources/SunburstView.swift) |
| Liste de dossiers, barre de chemin, ligne d’état | [`ExplorerView.swift`](../../Prototype/Sources/ExplorerView.swift) |
| État de l’app, analyse, corbeille, signets du sandbox | [`AppModel.swift`](../../Prototype/Sources/AppModel.swift) |

Cakely s’exécute dans l’App Sandbox. Il ne lit que ce que vous choisissez dans le sélecteur de dossiers standard de macOS et mémorise cette autorisation grâce à un signet à portée de sécurité (security-scoped bookmark). Pour analyser tout le disque de démarrage, accordez l’**Accès complet au disque** dans Réglages Système → Confidentialité et sécurité.

Les notes complètes de recherche et d’architecture se trouvent dans [`docs/phase-1-research-architecture.md`](../phase-1-research-architecture.md).

## Confidentialité

Tout reste sur votre Mac. Cakely n’effectue aucune requête réseau, ne collecte aucune statistique et ne nécessite aucun compte. Les analyses enregistrées sont stockées dans le conteneur propre à l’app et peuvent être supprimées dans **Réglages → Données**.

## Contribuer

Les rapports de bugs et les pull requests sont les bienvenus — en particulier les traductions et les améliorations d’accessibilité. Merci de garder l’interface simple : moins de boutons, des mots simples.

## Licence

Le code de Cakely est **consultable, mais ce n’est pas un logiciel libre**. Vous pouvez le lire et proposer des contributions, mais pas le copier, le modifier, le redistribuer ni publier vos propres versions. Tous droits réservés : voir [LICENSE](../../LICENSE).

# AGENTS.md — Bloom (iOS SwiftUI)

## 1. Identité du projet

- **Nom de l’application :** `Bloom`
- **Bundle Identifier :** `app.bloom.ios`
- **Dépôt GitHub :** `https://github.com/Leboxis/Bloom`
- **Plateforme :** iOS 18.0+ (avec support Liquid Glass iOS 26 via `#available(iOS 26.0, *)`), Swift 6, **100 % code SwiftUI/Swift**, avec 15 illustrations IA locales validées dans `Assets.xcassets/Symptoms`.
- **Confidentialité :** 100 % local sur l’appareil (persistance JSON protégée par `.completeFileProtection`, verrouillage Face ID via `LocalAuthentication`, aucun appel réseau ni SDK tiers).

## 2. Architecture & conventions de code

- `project.yml` : définition XcodeGen (`xcodegen generate` génère `Bloom.xcodeproj`, qui n’est pas commité).
- `Bloom/App/` : point d’entrée (`BloomApp.swift`), navigation par onglets (`RootTabView.swift`), écran de verrouillage biométrique (`AppLockGateView.swift`).
- `Bloom/DesignSystem/` : palette adaptative Light/Dark (`BloomColors.swift`), typographie & rayons (`BloomTypography.swift`), icônes vectorielles pures (`BloomLogoShape.swift`), composants réutilisables (`BloomComponents.swift`).
- `Bloom/Models/` & `Bloom/Store/` : modèles `Codable`/`Sendable`, moteur de calcul de cycle (`CycleEngine.swift`) et store `@Observable` (`CycleStore.swift`).
- `Bloom/Features/` : `Today`, `Logging`, `Calendar` (double style commutable dans Settings : **Bloom Native** + **Editorial Classic FR**), `Analytics`, `Settings`.
- **Règles SwiftUI :**
  - Ne jamais ajouter d’images PNG/JPG/SVG ni de dépendances tierces sans validation explicite. Les 15 illustrations IA de `Assets.xcassets/Symptoms` sont validées ; toute nouvelle illustration demande une validation séparée.
  - Utiliser `foregroundStyle()` (jamais `foregroundColor()`), `@Observable` (jamais `ObservableObject`), et conserver la phase menstruelle nommée `"Bleed"` (`CyclePhase.bleed`, `accentBleed`) distincte du nom de l’application (`Bloom`).

## 3. Source AltStore & CI/CD automatique sur `main`

- **Source AltStore :** `source.json` à la racine du dépôt.
  - URL publique AltStore : `https://raw.githubusercontent.com/Leboxis/Bloom/main/source.json`
  - Format AltStore 2.0 (`apps[0].versions` trié du plus récent au plus ancien).
- **Workflow GitHub Actions :** `.github/workflows/release.yml`
  - **Déclencheur :** chaque `push` sur `main` (hors modifications limitées à `source.json`, `README.md`, `AGENTS.md`, et hors commits contenant `[skip ci]`), ainsi que `workflow_dispatch`.
  - **Pipeline exécuté automatiquement sur `macos-15-intel` :**
    1. Génère `Bloom.xcodeproj` via `xcodegen generate`.
    2. Calcule automatiquement la version `1.0.<GITHUB_RUN_NUMBER>` et extrait le changelog depuis le dernier tag Git.
    3. Compile l’application iOS non signée (`xcodebuild ... CODE_SIGNING_ALLOWED=NO`) et empaquette `Payload/Bloom.app` dans `Bloom.ipa`.
    4. Crée une GitHub Release `v1.0.<GITHUB_RUN_NUMBER>` avec `Bloom.ipa` et le changelog.
    5. Met à jour `source.json` via `.github/scripts/update_altstore_source.py` (version, date UTC ISO-8601, `localizedDescription`, `downloadURL`, `size` en octets, `minOSVersion`).
    6. Commit et pousse `source.json` sur `main` avec le suffixe `[skip ci]` pour éviter toute boucle infinie.
- **Consignes pour les agents :**
  - **Ne pas éditer `apps[0].versions` à la main dans `source.json`** : laisser le workflow GitHub Actions publier et mettre à jour la liste des versions lors du push sur `main`.
  - Si une modification ne doit **pas** publier de nouvelle release AltStore (ex. documentation pure), utiliser `[skip ci]` ou ne toucher qu’aux fichiers ignorés (`README.md`, `AGENTS.md`, `source.json`).
  - Tout changement dans `project.yml`, `Bloom/Info.plist` ou les fichiers Swift doit préserver la compilation sans signature (`CODE_SIGNING_ALLOWED=NO`) sur `macos-15-intel`.

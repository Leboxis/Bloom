# Bloom (100% Code SwiftUI)

Application iOS de suivi de cycle **100 % SwiftUI / Swift**, **illustrations IA locales**, respectant le systÃ¨me de design *Bloom* (Light & Dark Mode adaptatifs) et intÃ©grant les **deux styles de calendrier** (style natif *Bloom* + style Ã©ditorial franÃ§ais de rÃ©fÃ©rence `IMG_8233.JPG`).

## GÃ©nÃ©rer et ouvrir le projet Xcode (macOS)

```bash
brew install xcodegen
xcodegen generate
open Bloom.xcodeproj
```

- **Cible minimale :** iOS 18.0 (`TabView` moderne + `@Observable`)
- **iOS 26 Liquid Glass :** `.tabBarMinimizeBehavior(.onScrollDown)` activÃ© automatiquement via `#available(iOS 26.0, *)`
- **ConfidentialitÃ© :** stockage JSON local protÃ©gÃ© (`.completeFileProtection`), aucune requÃªte rÃ©seau, verrouillage biomÃ©trique `LocalAuthentication` (Face ID)

## Vues implÃ©mentÃ©es

1. **Today (`TodayView.swift`)** â€” En-tÃªte date + actions circulaires, carte `CURRENT PHASE` (New York Italique 38 pt), carte `NEXT PERIOD`, banniÃ¨re confidentialitÃ© (`PrivacyHexagonIcon`), grille `Log` 2Ã—2.
2. **About Your Cycle (`AboutCycleSheet.swift`)** â€” Les 4 phases, explication des prÃ©dictions, sources cliquables (NHS, BMJ 2000), disclaimer.
3. **Log Period (`LogPeriodSheet.swift` + `FlowDropsView.swift`)** â€” 6 niveaux de flux avec grappes de gouttes 100 % code, notes, CTA fixe.
4. **Log Intimacy (`LogIntimacySheet.swift`)** â€” Protection (3 options radio), douleur optionnelle, notes, CTA fixe.
5. **Log Symptom(s) (`LogSymptomsSheet.swift`)** â€” Grille 2 colonnes de 16 symptÃ´mes multi-sÃ©lection, notes, CTA fixe.
6. **Log Note (`LogNoteSheet.swift`)** â€” Zone de saisie ancrÃ©e au-dessus du clavier, CTA fixe.
7. **Calendar (`CalendarView.swift`, `BloomCalendarView.swift`, `ReferenceCalendarView.swift`, `DayDetailSheet.swift`)** â€”
   - **Bloom Native** : lÃ©gende flottante `.ultraThinMaterial`, dÃ©filement vertical multi-mois, 5 Ã©tats visuels.
   - **Editorial Classic (FR)** : fondu clair, titres de mois en franÃ§ais centrÃ©s, rÃ¨gles corail (`#F45D81`), jours fertiles sarcelle (`#3C8D99`), ovulation en cercle de 16 points ronds, label `AUJ.`, indicateurs cÅ“ur rouge + point gris.
   - Commutable dans **Settings â†’ App Preferences â†’ Calendar Style**.
8. **Analytics (`AnalyticsView.swift` + `CycleDonutView.swift`)** â€” ContrÃ´le segmentÃ© `Last 6 Months` / `Last 12 Months`, banniÃ¨re info, donut 3 arcs arrondis, KPI 2 colonnes, Upcoming, Period Insights, Cycle & Period History, Logging Activity.
9. **Settings (`SettingsView.swift` + `SettingsDetailViews.swift`)** â€” Recherche temps rÃ©el, banniÃ¨re `Support Our Team`, 8 sections complÃ¨tes, toggles Light/Dark & Haptics, logo `BloomDropletBShape` 100 % `Path`, export JSON et Doctor's Report.
10. **Data Options (`DataOptionsView.swift`)** â€” SÃ©lecteur de date de derniÃ¨res rÃ¨gles, steppers `- | +` durÃ©e des rÃ¨gles & longueur du cycle, dÃ©tection de changement sur `Save Changes`.
11. **App Lock (`AppLockView.swift` + `AppLockGateView.swift`)** â€” Activation/dÃ©sactivation Face ID et Ã©cran de verrouillage au lancement / retour d'arriÃ¨re-plan.

## Illustrations, prédictions et couleur

- 15 illustrations vectorielles générées par IA, exportées en PNG transparent dans `Bloom/Assets.xcassets/Symptoms` et utilisées dans le sélecteur de symptômes.
- Les prédictions affichent une date unique. Dès le premier cycle complet, la moyenne pondérée de l’historique personnel remplace la longueur manuelle ; chaque nouvelle règle enregistrée affine l’ancre et la date suivante.
- Les écrans utilisent un fondu Bloom rose poudré, lavande et sauge, adaptatif en mode sombre. Les barres fixes utilisent un matériau translucide.

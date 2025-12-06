<!-- .github/copilot-instructions.md
Brief, actionable instructions for AI coding agents working on this Flutter app.
-->
# Guide rapide pour les agents AI — fa_fiche_partie

But rapide
- Petite application Flutter (UI single-screen) qui rend une fiche de score de ping-pong.
- Code principal : `lib/main.dart` (UI + logique locale dans un `StatefulWidget`).

Architecture & gros plan
- Single-page Flutter app : pas d'architecture multi-module visible. L'entrée est `lib/main.dart`.
- UI déclarative : la logique d'état est embarquée dans `_PingPongScoreSheetState` (variables privées `_timeoutIndexAPerier`, `_timeoutIndexWLeroy`, méthodes `_buildTimeoutRow`, `_getCurrentFormattedDate`).
- Présence de dépendances dans `pubspec.yaml` (ex. `provider`, `xml`, `signature`, `path_provider`, `intl`, `file_picker`) : plusieurs paquets listés mais le code public actuel reste centré sur `lib/main.dart`. Avant d'ajouter du code qui utilise ces paquets, recherchez d'autres fichiers qui les exploitent.

Principales conventions du projet
- Langue et commentaires : le code source utilise des identifiants et commentaires en français — conservez la cohérence si vous générez du texte/labels.
- Styles UI : tailles et bordures sont explicitement codées (ex. `Container(width: 450)`, `BorderSide(color: Colors.black, width: 1.0)`). Evitez de casser ces valeurs fixes lors de refactor UI.
- Visibilité des symboles : noms privés commencent par `_` (Dart convention) — continuez à utiliser les symboles privés pour l'état local.

Commandes fréquentes (Windows PowerShell)
- Installer dépendances :
```
flutter pub get
```
- Lancer l'application (débogage) sur l'appareil connecté ou émulateur :
```
flutter run
```
- Lancer sur Windows (si ciblé) :
```
flutter run -d windows
```
- Construire APK Android :
```
flutter build apk --release
```
- Construire via Gradle (Android native, depuis `android/` si nécessaire) :
```
cd android; .\gradlew.bat assembleDebug
```
- Lancer les tests unitaires :
```
flutter test
```

Points spécifiques à vérifier avant modifications
- `pubspec.yaml` a `publish_to: 'none'` (paquet privé). Si vous ajoutez une dépendance, mettez à jour `pubspec.yaml` et exécutez `flutter pub get`.
- Bien que `provider` soit listé, le `lib/main.dart` actuel n'utilise pas de pattern Provider/DI. Si vous introduisez Provider, placez-le au-dessus de `runApp(...)` et documentez l'étendue.
- Les assets/fonds/polices sont gérés via `pubspec.yaml` (aucun asset listé actuellement). Vérifiez `build/` et `ios/` si vous modifiez des ressources natives.

Exemples de patterns et fichiers clés
- Entrée de l'app : `lib/main.dart` — modifiez ici pour changer la fiche principale.
- Méthode utilitaire : `_getCurrentFormattedDate()` — exemple de méthode pure côté UI qui peut être extraite si on introduit des tests.
- Construction d'une ligne de cases à cocher mutuellement exclusives : `_buildTimeoutRow(player: 'A'|'W')` — utile comme référence lors de l'ajout de fonctionnalités similaires.

Conseils pour les PRs / modifications par un agent
- Ne pas casser la mise en page fixe : conservez `width: 450` et les bordures si vous modifiez le layout principal.
- Vérifier la présence d'autres fichiers Dart (actuellement `lib/` contient seulement `main.dart`). Si vous créez de nouveaux fichiers, placez-les sous `lib/` et mettez à jour `pubspec.yaml` si vous ajoutez assets.
- Pour toute modification de dépendances, inclure une ligne de test rapide dans la PR description expliquant comment exécuter l'app localement (ex. `flutter pub get && flutter run`).

Debug / CI notes
- CI probable : exécuter `flutter pub get` puis `flutter test`. Pour builds Android dans CI Windows/Linux, utilisez `flutter build apk` ou exécutez les tâches Gradle dans `android/`.
- Pour debugging UI, utilisez Flutter DevTools depuis VS Code/Android Studio.

Si quelque chose est introuvable
- Recherchez les usages de paquets en faisant une recherche sur le workspace (ex. `provider`, `file_picker`) avant d'ajouter du code lié.

Questions que je poserai en PR
- Voulez-vous que l'on externalise l'état (Provider/Bloc) pour faciliter les tests ?
- Préférence de langue pour les strings (FR vs i18n `intl`) — `intl` est dans `pubspec.yaml` si i18n doit être ajoutée.

---
Si une section manque ou si vous voulez plus de détails (ex. conventions de commit, CI exact), dites-le et j'affinerai ce fichier.

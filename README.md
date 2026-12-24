# BoostBox – Browser und FPS-Tipps fürs iPhone 13

BoostBox ist eine eigene, kleine iOS-App mit zwei Bereichen:

- **Browser**: ein einfacher Web-Browser auf Basis von WKWebView. Startseite ist roblox.com. Du kannst Adressen eingeben oder Suchbegriffe (Suche über DuckDuckGo), zurück und vorwärts gehen, die Startseite öffnen und neu laden. Links, die ein neues Fenster wollen, öffnen im selben Tab. Wenn eine Seite nicht lädt, zeigt die App eine Meldung mit „Erneut versuchen“.
- **Mehr FPS**: ein FPS-Test und eine Checkliste mit Tipps für mehr Leistung in Roblox auf dem iPhone 13.
  - Der **FPS-Test** misst mit CADisplayLink, wie flüssig die App selbst gerade läuft. Er läuft, solange der Bereich offen ist, und zeigt auch die maximale Bildrate des Displays (beim iPhone 13: 60 Hz).
  - Die **Checkliste** ist in „In Roblox“ und „Auf dem iPhone“ geteilt. Dein Fortschritt wird auf dem Gerät gespeichert, du kannst ihn zurücksetzen.

## Wichtig

BoostBox ist **kein Mod von Roblox**. Die App verändert Roblox nicht, greift nicht in Roblox ein und misst keine FPS von Roblox. Der FPS-Test misst nur die Bildrate der App selbst. iOS erlaubt keiner App, in eine andere App einzugreifen. Die Tipps stellst du selbst in Roblox und in den iPhone-Einstellungen ein.

## App bauen mit GitHub Actions

Der Workflow `.github/workflows/ios-build.yml` baut die App bei jedem Push auf `main` automatisch auf einem macOS-Runner von GitHub:

1. App-Icon erzeugen (`python3 tools/make_icon.py`)
2. Xcode-Projekt mit XcodeGen erzeugen
3. App ohne Signatur für das iPhone bauen
4. Die unsignierte IPA als Artefakt hochladen

Der Workflow startet den Build gleichzeitig auf vier Runnern (`macos-15-intel`, `macos-26-intel`, `macos-26`, `macos-15`). GitHub hat oft zu wenig macOS-Runner. So bekommt der Build schneller einen freien Runner. Jeder erfolgreiche Runner lädt ein Artefakt mit seinem Namen hoch, z. B. `BoostBox-unsigned-ipa-macos-15-intel`.

Das Ergebnis findest du auf GitHub: **Actions > Build iOS app > letzter erfolgreicher Lauf > Artifacts**.

Die IPA ist **nicht signiert**. iOS installiert sie nicht direkt. Du musst sie zuerst mit deiner Apple-ID signieren, zum Beispiel mit Sideloadly, AltStore oder Feather. Das geht auf Windows oder Mac.

## App auf dem Mac bauen und aufs iPhone bringen

- Ein Mac mit Xcode 16 oder neuer
- Ein iPhone 13 mit iOS 17 oder neuer (auch iOS 27)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)

1. Terminal im Projektordner öffnen.
2. `python3 tools/make_icon.py` ausführen. Das erzeugt das App-Icon.
3. `xcodegen generate` ausführen. Das erzeugt `BoostBox.xcodeproj`.
4. `open BoostBox.xcodeproj` ausführen.
5. In Xcode das Target **BoostBox** wählen und unter **Signing & Capabilities** dein Team setzen. Ändere die Bundle-ID `com.example.boostbox` in etwas Eigenes, z. B. `de.deinname.boostbox`.
6. Das iPhone 13 per Kabel anschließen und in Xcode als Ziel wählen.
7. Auf **Run** drücken. Beim ersten Mal muss das iPhone dem Mac vertrauen.
8. Auf dem iPhone: **Einstellungen > Allgemein > VPN & Geräteverwaltung** und die Entwickler-App vertrauen.

Mit einer kostenlosen Apple-ID läuft die App 7 Tage. Danach musst du sie neu installieren. Mit dem Apple Developer Program (99 $ pro Jahr) läuft sie ein Jahr.

## Eigene IPA erzeugen

Mit einem bezahlten Entwicklerkonto: In Xcode **Product > Archive**, dann **Distribute App > Ad Hoc** oder **Development** wählen und die IPA exportieren. Mit einer kostenlosen Apple-ID geht das nicht.

## Projektstruktur

```
project.yml                          XcodeGen-Konfiguration
.github/workflows/ios-build.yml      GitHub Actions Build auf macOS
BoostBox/
  BoostBoxApp.swift                  App-Einstieg
  RootView.swift                     Tab-Leiste (Browser, Mehr FPS)
  Browser/
    BrowserModel.swift               Lade-Logik, KVO, Navigation, Fehler
    WebView.swift                    WKWebView für SwiftUI
    BrowserView.swift                Adressleiste, Steuerleiste, Fehlerseite
  Performance/
    FPSMonitor.swift                 FPS-Test mit CADisplayLink
    PerformanceTips.swift            Tipp-Daten
    PerformanceView.swift            FPS-Test und Checkliste
  Assets.xcassets/                   App-Icon und Akzentfarbe
tools/
  make_icon.py                       erzeugt das App-Icon (nur Python-Standardbibliothek)
```

Das App-Icon und `BoostBox.xcodeproj` werden erzeugt und stehen darum nicht im Repository.

## Was geprüft wurde und was nicht

Der Swift-Code wird auf GitHub Actions mit Xcode gebaut (Ergebnis unter **Actions**). Die JSON-Dateien und `project.yml` sind zusätzlich mit einem Parser geprüft. Auf einem echten iPhone 13 lief die App noch nicht. Die Anleitung dafür steht oben.

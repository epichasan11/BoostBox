import Foundation

struct Tip: Identifiable {
    let id: String
    let title: String
    let detail: String
}

enum PerformanceTips {
    static let roblox: [Tip] = [
        Tip(
            id: "quality",
            title: "Grafikqualität senken",
            detail: "Öffne in einem Spiel das Roblox-Menü und tippe auf Einstellungen. Stelle den Regler für die Grafikqualität auf 4 oder niedriger. Das bringt meistens am meisten FPS."
        ),
        Tip(
            id: "game",
            title: "Spiel-Einstellungen prüfen",
            detail: "Viele Spiele haben eigene Regler für Schatten, Effekte oder Sichtweite. Öffne sie im Spiel und stelle sie niedriger."
        ),
        Tip(
            id: "effects",
            title: "Leichtere Spiele wählen",
            detail: "Spiele mit vielen Partikeln, Schatten und Regen sind schwer. Wähle leichtere Spiele, wenn du maximale FPS brauchst."
        )
    ]

    static let phone: [Tip] = [
        Tip(
            id: "lowpower",
            title: "Energiesparmodus aus",
            detail: "Der Energiesparmodus drosselt das iPhone. Schalte ihn unter Einstellungen > Batterie aus, während du spielst."
        ),
        Tip(
            id: "heat",
            title: "Hitze vermeiden",
            detail: "Ein heißes iPhone wird langsamer. Nimm die Hülle ab, meide direkte Sonne und spiele nicht beim Laden."
        ),
        Tip(
            id: "background",
            title: "Hintergrundaktualisierung aus",
            detail: "Einstellungen > Allgemein > Hintergrundaktualisierung > Aus. Das hält andere Apps im Hintergrund ruhig."
        ),
        Tip(
            id: "apps",
            title: "Andere Apps schließen",
            detail: "Wische vor dem Spielen andere Apps aus dem App-Umschalter. Das gibt Roblox mehr Speicher."
        ),
        Tip(
            id: "storage",
            title: "Speicher frei halten",
            detail: "Halte mindestens 5 GB frei. Unter Einstellungen > Allgemein > iPhone-Speicher siehst du, wie viel Platz du hast."
        ),
        Tip(
            id: "motion",
            title: "Bewegung reduzieren",
            detail: "Einstellungen > Bedienungshilfen > Bewegung > Bewegung reduzieren. Das spart etwas Leistung für System-Animationen."
        ),
        Tip(
            id: "update",
            title: "Alles aktuell halten",
            detail: "Lade iOS und Roblox im App Store aktuell. Updates enthalten oft Leistungs-Verbesserungen."
        ),
        Tip(
            id: "wifi",
            title: "Stabiles WLAN nutzen",
            detail: "Ein 5-GHz-WLAN ist oft stabiler als Mobilfunk. Das erhöht keine FPS, senkt aber die Verzögerung."
        )
    ]

    static let total: Int = roblox.count + phone.count
}

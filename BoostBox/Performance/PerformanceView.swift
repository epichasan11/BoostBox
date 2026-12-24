import Foundation
import SwiftUI

struct PerformanceView: View {
    @StateObject private var monitor = FPSMonitor()
    @State private var done: Set<String> = []

    private let storageKey = "boostbox.doneTips"

    var body: some View {
        NavigationStack {
            List {
                Section("FPS-Test") {
                    fpsTest
                }

                Section("In Roblox") {
                    ForEach(PerformanceTips.roblox) { tip in
                        row(tip)
                    }
                }

                Section("Auf dem iPhone") {
                    ForEach(PerformanceTips.phone) { tip in
                        row(tip)
                    }
                }

                Section("Wichtig zu wissen") {
                    Text("BoostBox ist ein eigener Begleiter und verändert Roblox nicht. Der FPS-Test misst nur die Bildrate dieser App, nicht die FPS von Roblox. Alle Tipps stellst du selbst in Roblox und in den iPhone-Einstellungen ein.")
                        .font(.subheadline)
                        .foregroundStyle(Color.secondary)
                }
            }
            .navigationTitle("Mehr FPS")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Text("\(done.count) von \(PerformanceTips.total)")
                        .font(.footnote)
                        .foregroundStyle(Color.secondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Zurücksetzen") {
                        done.removeAll()
                        save()
                    }
                    .disabled(done.isEmpty)
                }
            }
            .onAppear {
                load()
                monitor.start()
            }
            .onDisappear {
                monitor.stop()
            }
        }
    }

    private var fpsTest: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(monitor.fps > 0 ? String(format: "%.0f", monitor.fps) : "–")
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .monospacedDigit()
                Text("FPS")
                    .font(.headline)
                    .foregroundStyle(Color.secondary)
                Spacer()
                Text("Max. \(monitor.maxFPS) Hz")
                    .font(.footnote)
                    .foregroundStyle(Color.secondary)
            }

            Text("Der Test läuft, solange dieser Bereich offen ist. Er zeigt, wie flüssig dein iPhone 13 gerade läuft. Starte ihn vor und nach einem Tipp und vergleiche die Werte.")
                .font(.footnote)
                .foregroundStyle(Color.secondary)
        }
        .padding(.vertical, 4)
    }

    private func row(_ tip: Tip) -> some View {
        let isDone = done.contains(tip.id)
        return Button {
            toggle(tip)
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isDone ? Color.green : Color.secondary)
                    .font(.title3)

                VStack(alignment: .leading, spacing: 3) {
                    Text(tip.title)
                        .font(.body.weight(.semibold))
                        .strikethrough(isDone, color: .secondary)
                        .foregroundStyle(isDone ? Color.secondary : Color.primary)
                    Text(tip.detail)
                        .font(.subheadline)
                        .foregroundStyle(Color.secondary)
                }
            }
            .padding(.vertical, 2)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func load() {
        done = Set(UserDefaults.standard.stringArray(forKey: storageKey) ?? [])
    }

    private func save() {
        UserDefaults.standard.set(Array(done), forKey: storageKey)
    }

    private func toggle(_ tip: Tip) {
        if done.contains(tip.id) {
            done.remove(tip.id)
        } else {
            done.insert(tip.id)
        }
        save()
    }
}

#Preview {
    PerformanceView()
}

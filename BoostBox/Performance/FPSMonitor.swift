import Combine
import Foundation
import QuartzCore
import UIKit

/// Measures the frame rate of this app with CADisplayLink.
/// It can only measure BoostBox itself, not other apps such as Roblox.
final class FPSMonitor: NSObject, ObservableObject {
    @Published private(set) var fps: Double = 0
    @Published private(set) var maxFPS: Int = 60

    private var displayLink: CADisplayLink?
    private var lastTimestamp: CFTimeInterval?
    private var frameCount = 0

    override init() {
        super.init()
        maxFPS = Self.screenMaxFPS()
    }

    private static func screenMaxFPS() -> Int {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        return scenes.first?.screen.maximumFramesPerSecond ?? 60
    }

    func start() {
        guard displayLink == nil else { return }
        lastTimestamp = nil
        frameCount = 0
        let link = CADisplayLink(target: self, selector: #selector(tick(_:)))
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    func stop() {
        displayLink?.invalidate()
        displayLink = nil
        lastTimestamp = nil
        frameCount = 0
        fps = 0
    }

    @objc private func tick(_ link: CADisplayLink) {
        guard let last = lastTimestamp else {
            lastTimestamp = link.timestamp
            return
        }
        let elapsed = link.timestamp - last
        // After the app returns from the background, start a new sample.
        if elapsed > 2 {
            frameCount = 0
            lastTimestamp = link.timestamp
            return
        }
        frameCount += 1
        if elapsed >= 0.5 {
            fps = Double(frameCount) / elapsed
            frameCount = 0
            lastTimestamp = link.timestamp
        }
    }
}

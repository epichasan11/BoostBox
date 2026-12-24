import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            BrowserView()
                .tabItem {
                    Label("Browser", systemImage: "globe")
                }
            PerformanceView()
                .tabItem {
                    Label("Mehr FPS", systemImage: "speedometer")
                }
        }
    }
}

#Preview {
    RootView()
}

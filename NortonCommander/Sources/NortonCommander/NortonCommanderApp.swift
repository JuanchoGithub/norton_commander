import SwiftUI

@main
struct NortonCommanderApp: App {
    init() {
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .newItem) { }
            CommandGroup(replacing: .help) {
                Button("Norton Commander Help") {
                    // Help logic
                }
            }
        }
    }
}

struct ContentView: View {
    var body: some View {
        DualPaneView()
            .frame(minWidth: 800, minHeight: 600)
    }
}

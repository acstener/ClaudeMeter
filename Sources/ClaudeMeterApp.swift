import SwiftUI
import AppKit

@main
struct ClaudeMeterApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // Empty scene - we only use the menu bar
        Settings {
            EmptyView()
        }
        .commands {
            CommandGroup(replacing: .newItem) {}
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate, ObservableObject {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private var usageService: UsageService!
    private var hostingView: NSHostingView<MenuBarView>!

    @Published var currentCost: Double = 0
    @Published var previousCost: Double = 0
    @Published var isAnimating: Bool = false
    @Published var costDelta: Double = 0
    @Published var modelBreakdowns: [ModelBreakdown] = []

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide from dock
        NSApp.setActivationPolicy(.accessory)

        // Close any windows that might have opened
        for window in NSApp.windows {
            window.close()
        }

        usageService = UsageService()

        // Create status bar item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            // Create the SwiftUI view for the menu bar
            let menuBarView = MenuBarView(appDelegate: self)
            hostingView = NSHostingView(rootView: menuBarView)
            hostingView.frame = NSRect(x: 0, y: 0, width: 72, height: 22)

            button.addSubview(hostingView)
            button.frame = hostingView.frame
            button.action = #selector(togglePopover)
            button.target = self
        }

        // Create popover
        popover = NSPopover()
        popover.contentSize = NSSize(width: 260, height: 180)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(rootView: PopoverView(appDelegate: self))

        // Initial fetch
        fetchUsage()

        // Set up timer for periodic updates (every 30 seconds)
        Timer.scheduledTimer(withTimeInterval: 30.0, repeats: true) { [weak self] _ in
            self?.fetchUsage()
        }
    }

    func fetchUsage() {
        usageService.fetchTodayUsage { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }

                switch result {
                case .success(let usage):
                    self.previousCost = self.currentCost
                    let newCost = usage.totalCost
                    self.modelBreakdowns = usage.modelBreakdowns

                    // Trigger animation if cost increased
                    if newCost > self.previousCost && self.previousCost > 0 {
                        self.costDelta = newCost - self.previousCost
                        self.isAnimating = true

                        // Animate to the new value
                        withAnimation(.easeOut(duration: 0.8)) {
                            self.currentCost = newCost
                        }

                        // Reset animation flag after delay
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            self.isAnimating = false
                            self.costDelta = 0
                        }
                    } else {
                        self.currentCost = newCost
                    }

                case .failure(let error):
                    print("Error fetching usage: \(error)")
                }
            }
        }
    }

    @objc func togglePopover() {
        if let button = statusItem.button {
            if popover.isShown {
                popover.performClose(nil)
            } else {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            }
        }
    }
}

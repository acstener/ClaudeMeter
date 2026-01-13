import SwiftUI

/// Menu bar version - rolling counter effect like a fruit machine
struct MenuBarRollingCost: View {
    let cost: Double
    let isAnimating: Bool

    @State private var displayedCost: Double = 0
    @State private var animationTimer: Timer?

    var body: some View {
        Text(String(format: "$%.2f", displayedCost))
            .font(.system(size: 12, weight: .semibold, design: .monospaced))
            .foregroundColor(.primary)  // No color change
            .onChange(of: cost) { newValue in
                animateToNewValue(to: newValue)
            }
            .onAppear {
                displayedCost = cost
            }
    }

    private func animateToNewValue(to newValue: Double) {
        let oldValue = displayedCost

        guard newValue > oldValue else {
            displayedCost = newValue
            return
        }

        // Cancel any existing animation
        animationTimer?.invalidate()

        let difference = newValue - oldValue
        let steps = 50  // More steps for ultra-smooth motion
        let totalDuration = 1.5 // Slower - 1.5 seconds total
        let stepDuration = totalDuration / Double(steps)
        var currentStep = 0

        animationTimer = Timer.scheduledTimer(withTimeInterval: stepDuration, repeats: true) { timer in
            currentStep += 1

            // Ease-in-out curve (slow-fast-slow like a fruit machine)
            // Using sine easing for that smooth slot machine feel
            let progress = Double(currentStep) / Double(steps)
            let easedProgress = (1 - cos(progress * .pi)) / 2  // Sine ease-in-out

            displayedCost = oldValue + (difference * easedProgress)

            if currentStep >= steps {
                timer.invalidate()
                displayedCost = newValue
            }
        }
    }
}

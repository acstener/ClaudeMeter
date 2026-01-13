import SwiftUI

struct MenuBarView: View {
    @ObservedObject var appDelegate: AppDelegate

    var body: some View {
        MenuBarRollingCost(
            cost: appDelegate.currentCost,
            isAnimating: appDelegate.isAnimating
        )
        .frame(width: 72, height: 22)
    }
}

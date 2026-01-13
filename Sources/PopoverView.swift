import SwiftUI

struct PopoverView: View {
    @ObservedObject var appDelegate: AppDelegate

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Image(systemName: "dollarsign.circle.fill")
                    .foregroundColor(.green)
                    .font(.system(size: 16))
                Text("ClaudeMeter")
                    .font(.system(size: 14, weight: .semibold))
                Spacer()
                Text("Today")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.secondary.opacity(0.15))
                    .cornerRadius(4)
            }

            // Total cost - the star of the show
            HStack(alignment: .firstTextBaseline) {
                Text("$")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(appDelegate.isAnimating ? .green : .primary)
                Text(String(format: "%.2f", appDelegate.currentCost))
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundColor(appDelegate.isAnimating ? .green : .primary)
                    .contentTransition(.numericText())
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, 4)

            Divider()

            // Model breakdown
            if !appDelegate.modelBreakdowns.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(appDelegate.modelBreakdowns.sorted(by: { $0.cost > $1.cost }), id: \.modelName) { breakdown in
                        HStack {
                            Circle()
                                .fill(colorForModel(breakdown.modelName))
                                .frame(width: 8, height: 8)
                            Text(formatModelName(breakdown.modelName))
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(String(format: "$%.2f", breakdown.cost))
                                .font(.system(size: 12, weight: .medium, design: .monospaced))
                        }
                    }
                }
            }

            Spacer()

            // Footer
            HStack {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 9))
                    .foregroundColor(.secondary)
                Text("Updates every 30s")
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
                Spacer()
                Button(action: { NSApplication.shared.terminate(nil) }) {
                    Text("Quit")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                .onHover { hovering in
                    if hovering {
                        NSCursor.pointingHand.push()
                    } else {
                        NSCursor.pop()
                    }
                }
            }
        }
        .padding(16)
        .frame(width: 260, height: 220)
    }

    private func formatModelName(_ name: String) -> String {
        if name.contains("opus") {
            return "Opus 4.5"
        } else if name.contains("sonnet") {
            return "Sonnet 4"
        } else if name.contains("haiku") {
            return "Haiku 4"
        }
        return name
    }

    private func colorForModel(_ name: String) -> Color {
        if name.contains("opus") {
            return .purple
        } else if name.contains("sonnet") {
            return .blue
        } else if name.contains("haiku") {
            return .orange
        }
        return .gray
    }
}

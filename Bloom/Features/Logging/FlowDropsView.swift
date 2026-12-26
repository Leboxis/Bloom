import SwiftUI

struct FlowDropsView: View {
    let intensity: FlowIntensity

    var body: some View {
        Group {
            switch intensity.visualLevel {
            case 0:
                Image(systemName: "questionmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(BloomColors.accentIntimacy)
            case 1:
                drop(size: 11, color: BloomColors.accentBleed.opacity(0.45))
            case 2:
                HStack(spacing: 2) {
                    drop(size: 10, color: BloomColors.accentBleed.opacity(0.65))
                    drop(size: 10, color: BloomColors.accentBleed.opacity(0.65))
                }
            case 3:
                HStack(spacing: 2) {
                    drop(size: 10, color: BloomColors.accentBleed.opacity(0.90))
                    drop(size: 10, color: BloomColors.accentBleed.opacity(0.90))
                }
            case 4:
                VStack(spacing: 1) {
                    drop(size: 8.5, color: BloomColors.accentBleed.opacity(0.85))
                    HStack(spacing: 2) {
                        drop(size: 8.5, color: BloomColors.accentBleed.opacity(0.85))
                        drop(size: 8.5, color: BloomColors.accentBleed.opacity(0.85))
                    }
                }
            default:
                VStack(spacing: 1) {
                    drop(size: 8.5, color: BloomColors.accentBleed)
                    HStack(spacing: 2) {
                        drop(size: 8.5, color: BloomColors.accentBleed)
                        drop(size: 8.5, color: BloomColors.accentBleed)
                    }
                }
            }
        }
        .frame(width: 26, height: 24)
        .accessibilityHidden(true)
    }

    private func drop(size: CGFloat, color: Color) -> some View {
        Image(systemName: "drop.fill")
            .font(.system(size: size))
            .foregroundStyle(color)
    }
}

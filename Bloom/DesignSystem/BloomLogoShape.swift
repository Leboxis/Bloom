import SwiftUI

/// Central luminous droplet-petal of the Bloom Lotus logo (normalized to 1024x1024 coordinates).
struct BloomLotusCenterPetalShape: Shape {
    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 1024.0
        let sy = rect.height / 1024.0
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * sx, y: rect.minY + y * sy)
        }

        var path = Path()
        path.move(to: pt(512, 214))
        path.addCurve(to: pt(650, 592), control1: pt(608, 358), control2: pt(656, 482))
        path.addCurve(to: pt(512, 764), control1: pt(644, 688), control2: pt(586, 764))
        path.addCurve(to: pt(374, 592), control1: pt(438, 764), control2: pt(380, 688))
        path.addCurve(to: pt(512, 214), control1: pt(368, 482), control2: pt(416, 358))
        path.closeSubpath()
        return path
    }
}

/// Left sweeping lotus petal (normalized to 1024x1024 coordinates).
struct BloomLotusLeftPetalShape: Shape {
    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 1024.0
        let sy = rect.height / 1024.0
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * sx, y: rect.minY + y * sy)
        }

        var path = Path()
        path.move(to: pt(512, 764))
        path.addCurve(to: pt(186, 408), control1: pt(330, 744), control2: pt(194, 600))
        path.addCurve(to: pt(466, 564), control1: pt(284, 404), control2: pt(392, 456))
        path.addCurve(to: pt(512, 764), control1: pt(494, 608), control2: pt(506, 676))
        path.closeSubpath()
        return path
    }
}

/// Right sweeping lotus petal (normalized to 1024x1024 coordinates).
struct BloomLotusRightPetalShape: Shape {
    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 1024.0
        let sy = rect.height / 1024.0
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * sx, y: rect.minY + y * sy)
        }

        var path = Path()
        path.move(to: pt(512, 764))
        path.addCurve(to: pt(838, 408), control1: pt(694, 744), control2: pt(830, 600))
        path.addCurve(to: pt(558, 564), control1: pt(740, 404), control2: pt(632, 456))
        path.addCurve(to: pt(512, 764), control1: pt(530, 608), control2: pt(518, 676))
        path.closeSubpath()
        return path
    }
}

/// Official Bloom "Lotus Velours & Brume" app mark rendered 100% in SwiftUI.
struct BloomLogoBadge: View {
    var size: CGFloat = BloomGeometry.settingsBadgeSize

    var body: some View {
        ZStack {
            // Deep velvety burgundy background
            RadialGradient(
                colors: [
                    Color(hex: 0x8F435E),
                    Color(hex: 0x6E2E47),
                    Color(hex: 0x431829)
                ],
                center: UnitPoint(x: 0.5, y: 0.44),
                startRadius: 0,
                endRadius: size * 0.72
            )

            // Soft rose ambient aura
            RadialGradient(
                colors: [
                    Color(hex: 0xFCE4EC, alpha: 0.34),
                    Color(hex: 0xB96A84, alpha: 0.10),
                    Color(hex: 0x6E2E47, alpha: 0.0)
                ],
                center: .center,
                startRadius: 0,
                endRadius: size * 0.44
            )

            // Left sweeping petal
            BloomLotusLeftPetalShape()
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color(hex: 0xE2EFE6, alpha: 0.92), location: 0.0),
                            .init(color: Color(hex: 0xF7E6EC, alpha: 0.82), location: 0.32),
                            .init(color: Color(hex: 0xD496AA, alpha: 0.46), location: 0.76),
                            .init(color: Color(hex: 0x8A415B, alpha: 0.12), location: 1.0)
                        ],
                        startPoint: UnitPoint(x: 0.06, y: 0.08),
                        endPoint: UnitPoint(x: 0.92, y: 0.94)
                    )
                )
                .overlay(
                    BloomLotusLeftPetalShape()
                        .stroke(Color.white.opacity(0.34), lineWidth: max(0.5, size * 0.003))
                )

            // Right sweeping petal
            BloomLotusRightPetalShape()
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color(hex: 0xE2EFE6, alpha: 0.92), location: 0.0),
                            .init(color: Color(hex: 0xF7E6EC, alpha: 0.82), location: 0.32),
                            .init(color: Color(hex: 0xD496AA, alpha: 0.46), location: 0.76),
                            .init(color: Color(hex: 0x8A415B, alpha: 0.12), location: 1.0)
                        ],
                        startPoint: UnitPoint(x: 0.94, y: 0.08),
                        endPoint: UnitPoint(x: 0.08, y: 0.94)
                    )
                )
                .overlay(
                    BloomLotusRightPetalShape()
                        .stroke(Color.white.opacity(0.34), lineWidth: max(0.5, size * 0.003))
                )

            // Center luminous droplet petal
            BloomLotusCenterPetalShape()
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color.white, location: 0.0),
                            .init(color: Color(hex: 0xFAF3F5, alpha: 0.95), location: 0.46),
                            .init(color: Color(hex: 0xE7BAC9, alpha: 0.72), location: 0.82),
                            .init(color: Color(hex: 0xB86B84, alpha: 0.28), location: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    BloomLotusCenterPetalShape()
                        .stroke(Color.white.opacity(0.55), lineWidth: max(0.6, size * 0.0035))
                )
                .shadow(color: Color(hex: 0x280B17, alpha: 0.42), radius: size * 0.025, x: 0, y: size * 0.022)

            // Subtle pearl-sage dewdrop accent under the bloom
            Circle()
                .fill(Color(hex: 0xCBE0D0, alpha: 0.88))
                .frame(width: size * 0.028, height: size * 0.028)
                .offset(y: size * 0.29)
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.23, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Pure SwiftUI hexagon shield with a keyhole cutout for the Privacy banner.
struct PrivacyHexagonIcon: View {
    var size: CGFloat = 24
    var color: Color = BloomColors.accentInfo

    var body: some View {
        ZStack {
            HexagonShape()
                .stroke(color, style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round))

            VStack(spacing: 0) {
                Circle()
                    .fill(color)
                    .frame(width: size * 0.22, height: size * 0.22)
                RoundedRectangle(cornerRadius: 1)
                    .fill(color)
                    .frame(width: size * 0.12, height: size * 0.22)
                    .offset(y: -1)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

struct HexagonShape: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        var path = Path()

        for index in 0..<6 {
            let angle = (Double(index) * 60.0 - 90.0) * .pi / 180.0
            let point = CGPoint(
                x: center.x + CGFloat(cos(angle)) * radius,
                y: center.y + CGFloat(sin(angle)) * radius
            )
            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}

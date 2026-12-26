import SwiftUI

/// Pure SwiftUI vector logo for "About Bloom": a stylized droplet-shaped "b".
struct BloomDropletBShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()

        // Vertical stem of "b" tapering gently at the top like a droplet
        let stemWidth = w * 0.22
        let stemX = w * 0.26
        let stemTop = h * 0.14
        let bowlCenterY = h * 0.62
        let bowlRadius = w * 0.28

        path.addRoundedRect(
            in: CGRect(x: stemX, y: stemTop, width: stemWidth, height: h * 0.68),
            cornerSize: CGSize(width: stemWidth / 2, height: stemWidth / 2)
        )

        // Organic droplet bowl attached to the right side of the stem
        var bowl = Path()
        bowl.move(to: CGPoint(x: stemX + stemWidth * 0.5, y: bowlCenterY - bowlRadius))
        bowl.addCurve(
            to: CGPoint(x: stemX + stemWidth * 0.5 + bowlRadius * 1.45, y: bowlCenterY),
            control1: CGPoint(x: stemX + stemWidth * 0.5 + bowlRadius * 0.95, y: bowlCenterY - bowlRadius * 1.05),
            control2: CGPoint(x: stemX + stemWidth * 0.5 + bowlRadius * 1.45, y: bowlCenterY - bowlRadius * 0.5)
        )
        bowl.addCurve(
            to: CGPoint(x: stemX + stemWidth * 0.5, y: bowlCenterY + bowlRadius),
            control1: CGPoint(x: stemX + stemWidth * 0.5 + bowlRadius * 1.45, y: bowlCenterY + bowlRadius * 0.58),
            control2: CGPoint(x: stemX + stemWidth * 0.5 + bowlRadius * 0.85, y: bowlCenterY + bowlRadius)
        )
        bowl.addLine(to: CGPoint(x: stemX + stemWidth * 0.5, y: bowlCenterY - bowlRadius))
        bowl.closeSubpath()

        path.addPath(bowl)
        return path
    }
}

struct BloomLogoBadge: View {
    var size: CGFloat = BloomGeometry.settingsBadgeSize

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.25, style: .continuous)
                .fill(BloomColors.accentBleed)

            BloomDropletBShape()
                .fill(Color.white)
                .padding(size * 0.14)

            // Inner counter hole to sharpen the "b" silhouette
            Circle()
                .fill(BloomColors.accentBleed)
                .frame(width: size * 0.17, height: size * 0.17)
                .offset(x: size * 0.06, y: size * 0.10)
        }
        .frame(width: size, height: size)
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

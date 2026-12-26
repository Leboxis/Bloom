import SwiftUI
import UIKit

// MARK: - Organic Feminine Color Palette

extension Color {
    /// Fond principal : blanc cassé / crème chaud (#FFF9F7 en mode clair).
    static let bloomCreamBackground = Color.adaptive(light: 0xFFF9F7, dark: 0x191215)

    /// Surface de carte principale : blanc pur en clair, prune velours en sombre.
    static let bloomCardSurface = Color.adaptive(light: 0xFFFFFF, dark: 0x241A1F)

    /// Surface secondaire légèrement rosée pour champs, badges et boutons secondaires.
    static let bloomCardSurfaceSecondary = Color.adaptive(light: 0xFDF0F3, dark: 0x2F2228)

    /// Bordure ultra-fine rose pâle (#F8E1E7).
    static let bloomRoseBorder = Color.adaptive(light: 0xF8E1E7, dark: 0x4A333C)

    /// Teinte d’ombre rosée très douce (jamais de gris/noir dur).
    static let bloomRoseShadow = Color.adaptive(light: 0xD95D78, dark: 0x14080D)

    // MARK: Accents de cycle

    /// Accent principal (Règles / Bleed) : rose framboise / terracotta doux (#D95D78).
    static let bloomRaspberry = Color.adaptive(light: 0xD95D78, dark: 0xE87690)

    /// Phase folliculaire : pêche doux (#F7B299).
    static let bloomPeach = Color.adaptive(light: 0xF7B299, dark: 0xF2A68C)

    /// Phase d’ovulation / fenêtre fertile : lavande pastel (#C3B1E1).
    static let bloomLavender = Color.adaptive(light: 0xC3B1E1, dark: 0xCCBBE8)

    /// Phase lutéale : sauge poudré (#B5CBB7).
    static let bloomSage = Color.adaptive(light: 0xB5CBB7, dark: 0xA8C4AA)

    // MARK: Variantes contrastées pour texte/icônes sur fond clair (WCAG AA)

    static let bloomPeachInk = Color.adaptive(light: 0xB85D43, dark: 0xF7B299)
    static let bloomLavenderInk = Color.adaptive(light: 0x6E5696, dark: 0xD2C3EB)
    static let bloomSageInk = Color.adaptive(light: 0x4C7352, dark: 0xB5CBB7)

    // MARK: Textes (aucun noir pur #000000)

    /// Texte principal : prune très foncé (#3D242C).
    static let bloomTextPrimary = Color.adaptive(light: 0x3D242C, dark: 0xFBF3F5)

    /// Texte secondaire : taupe rosé (#8C6F77).
    static let bloomTextSecondary = Color.adaptive(light: 0x8C6F77, dark: 0xC4AAB2)

    /// Texte tertiaire doux pour chevrons et repères discrets.
    static let bloomTextTertiary = Color.adaptive(light: 0xB398A0, dark: 0x8F767E)
}

// MARK: - AppTheme Design System

enum AppTheme {
    // MARK: Typography (Dynamic Type compatible)

    enum Typography {
        /// Titre héroïque éditorial (ex. nom de phase).
        static let heroTitle = Font.system(.largeTitle, design: .serif, weight: .regular).italic()

        /// Chiffres clés éditoriaux (ex. "Jour 14", moyennes).
        static let heroNumber = Font.system(.largeTitle, design: .serif, weight: .semibold)

        /// En-tête d’écran principal.
        static let screenTitle = Font.system(.title2, design: .serif, weight: .semibold)

        /// Titre de feuille modale / section majeure.
        static let sheetTitle = Font.system(.title, design: .serif, weight: .semibold)

        /// Titre de carte ou de section.
        static let sectionTitle = Font.system(.title3, design: .serif, weight: .semibold)

        /// Chiffres KPI secondaires.
        static let kpiNumber = Font.system(.title2, design: .serif, weight: .bold)

        /// Labels, boutons et contenus courants en arrondi doux.
        static let headline = Font.system(.headline, design: .rounded, weight: .semibold)
        static let bodyLarge = Font.system(.body, design: .rounded, weight: .regular)
        static let bodyMedium = Font.system(.subheadline, design: .rounded, weight: .medium)
        static let bodySmall = Font.system(.subheadline, design: .rounded, weight: .regular)
        static let caption = Font.system(.footnote, design: .rounded, weight: .medium)
        static let micro = Font.system(.caption, design: .rounded, weight: .medium)
        static let overline = Font.system(.caption2, design: .rounded, weight: .semibold)
    }

    // MARK: Geometry & Radii

    enum Radii {
        static let hero: CGFloat = 32
        static let card: CGFloat = 26
        static let tile: CGFloat = 24
        static let control: CGFloat = 20
        static let chip: CGFloat = 16
        static let badge: CGFloat = 12
    }

    // MARK: Motion

    enum Motion {
        static let gentleSpring = Animation.spring(response: 0.45, dampingFraction: 0.75)
    }

    // MARK: Gradients

    enum Gradients {
        static let canvasWash = LinearGradient(
            stops: [
                .init(color: Color.bloomPeach.opacity(0.18), location: 0.0),
                .init(color: Color.bloomCreamBackground, location: 0.42),
                .init(color: Color.bloomLavender.opacity(0.14), location: 0.78),
                .init(color: Color.bloomSage.opacity(0.14), location: 1.0)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let cycleRing = AngularGradient(
            gradient: Gradient(stops: [
                .init(color: Color.bloomRaspberry, location: 0.0),
                .init(color: Color.bloomPeach, location: 0.30),
                .init(color: Color.bloomLavender, location: 0.62),
                .init(color: Color.bloomSage, location: 0.86),
                .init(color: Color.bloomRaspberry, location: 1.0)
            ]),
            center: .center,
            startAngle: .degrees(-90),
            endAngle: .degrees(270)
        )

        static let primaryCTA = LinearGradient(
            colors: [
                Color.bloomRaspberry,
                Color(hex: 0xC44967)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static func phaseAccent(for phase: CyclePhase) -> Color {
            switch phase {
            case .bleed: return .bloomRaspberry
            case .follicular: return .bloomPeach
            case .fertileWindow: return .bloomLavender
            case .luteal: return .bloomSage
            }
        }

        static func phaseInk(for phase: CyclePhase) -> Color {
            switch phase {
            case .bleed: return .bloomRaspberry
            case .follicular: return .bloomPeachInk
            case .fertileWindow: return .bloomLavenderInk
            case .luteal: return .bloomSageInk
            }
        }

        static func phaseSoftGradient(for phase: CyclePhase) -> LinearGradient {
            let primary = phaseAccent(for: phase)
            return LinearGradient(
                colors: [
                    primary.opacity(0.24),
                    primary.opacity(0.06),
                    Color.clear
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

// MARK: - Feminine Card ViewModifier

struct FeminineCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    var cornerRadius: CGFloat = AppTheme.Radii.card
    var useMaterial: Bool = false
    var fill: Color = .bloomCardSurface
    var showBorder: Bool = true

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        content
            .background {
                if useMaterial {
                    shape
                        .fill(.ultraThinMaterial)
                        .overlay(shape.fill(fill.opacity(colorScheme == .dark ? 0.32 : 0.62)))
                } else {
                    shape.fill(fill)
                }
            }
            .overlay {
                if showBorder {
                    shape.strokeBorder(Color.bloomRoseBorder.opacity(0.6), lineWidth: 1)
                }
            }
            .shadow(
                color: Color.bloomRoseShadow.opacity(colorScheme == .dark ? 0.24 : 0.09),
                radius: 18,
                x: 0,
                y: 8
            )
            .shadow(
                color: Color.bloomRoseShadow.opacity(colorScheme == .dark ? 0.14 : 0.04),
                radius: 4,
                x: 0,
                y: 2
            )
    }
}

extension View {
    /// Style de carte féminin et aérien : surface pure ou `.ultraThinMaterial`, bordure rose pâle et ombre rosée douce.
    func feminineCardStyle(
        cornerRadius: CGFloat = AppTheme.Radii.card,
        useMaterial: Bool = false,
        fill: Color = .bloomCardSurface,
        showBorder: Bool = true
    ) -> some View {
        modifier(
            FeminineCardModifier(
                cornerRadius: cornerRadius,
                useMaterial: useMaterial,
                fill: fill,
                showBorder: showBorder
            )
        )
    }
}

// MARK: - Organic Pure-SwiftUI Shapes & Visuals

/// Vague organique douce dessinée en `Path` pour habiller le haut d’écran.
struct OrganicWaveShape: Shape {
    var amplitude: CGFloat = 24

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let baseHeight = rect.height - amplitude

        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: baseHeight))
        path.addCurve(
            to: CGPoint(x: rect.midX, y: baseHeight + amplitude * 0.45),
            control1: CGPoint(x: rect.width * 0.82, y: baseHeight + amplitude * 1.15),
            control2: CGPoint(x: rect.width * 0.64, y: baseHeight - amplitude * 0.35)
        )
        path.addCurve(
            to: CGPoint(x: rect.minX, y: baseHeight - amplitude * 0.1),
            control1: CGPoint(x: rect.width * 0.34, y: baseHeight + amplitude * 1.1),
            control2: CGPoint(x: rect.width * 0.16, y: baseHeight + amplitude * 0.5)
        )
        path.closeSubpath()
        return path
    }
}

/// Arrière-plan crème chaud avec halos pastel organiques floutés et vague supérieure.
struct OrganicAmbientBackground: View {
    @Environment(\.colorScheme) private var colorScheme
    var accentPhase: CyclePhase? = nil

    var body: some View {
        let blobOpacity: Double = colorScheme == .dark ? 0.18 : 0.34

        ZStack {
            Color.bloomCreamBackground

            AppTheme.Gradients.canvasWash

            // Halos pastel floutés organiques (100 % code)
            GeometryReader { proxy in
                let width = proxy.size.width
                let height = proxy.size.height

                ZStack {
                    OrganicWaveShape(amplitude: 28)
                        .fill(
                            LinearGradient(
                                colors: [
                                    (accentPhase.map(AppTheme.Gradients.phaseAccent(for:)) ?? Color.bloomRaspberry)
                                        .opacity(colorScheme == .dark ? 0.16 : 0.13),
                                    Color.bloomPeach.opacity(colorScheme == .dark ? 0.08 : 0.09),
                                    Color.clear
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(height: min(240, height * 0.32))
                        .frame(maxHeight: .infinity, alignment: .top)

                    Circle()
                        .fill(Color.bloomPeach.opacity(blobOpacity))
                        .frame(width: width * 0.72, height: width * 0.72)
                        .blur(radius: 60)
                        .offset(x: -width * 0.32, y: -height * 0.28)

                    Circle()
                        .fill(Color.bloomLavender.opacity(blobOpacity * 0.95))
                        .frame(width: width * 0.68, height: width * 0.68)
                        .blur(radius: 60)
                        .offset(x: width * 0.36, y: -height * 0.08)

                    Circle()
                        .fill(Color.bloomSage.opacity(blobOpacity * 0.85))
                        .frame(width: width * 0.64, height: width * 0.64)
                        .blur(radius: 60)
                        .offset(x: -width * 0.22, y: height * 0.34)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .allowsHitTesting(false)
        }
        .ignoresSafeArea()
    }
}

/// Anneau de progression du cycle avec dégradé angulaire et extrémités arrondies.
struct CycleProgressRing: View {
    let cycleDay: Int
    let cycleLength: Int
    let phase: CyclePhase
    let lang: AppLanguage

    @ScaledMetric(relativeTo: .body) private var ringDiameter: CGFloat = 178
    @ScaledMetric(relativeTo: .body) private var strokeWidth: CGFloat = 14
    @State private var animatedProgress: Double = 0

    private var targetProgress: Double {
        guard cycleLength > 0 else { return 0 }
        return min(max(Double(cycleDay) / Double(cycleLength), 0.04), 1.0)
    }

    var body: some View {
        let clampedDiameter = min(max(ringDiameter, 168), 236)
        let clampedStroke = min(max(strokeWidth, 12), 18)
        let phaseAccent = AppTheme.Gradients.phaseAccent(for: phase)
        let phaseInk = AppTheme.Gradients.phaseInk(for: phase)

        ZStack {
            // Halo intérieur doux
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            phaseAccent.opacity(0.20),
                            Color.bloomCardSurface.opacity(0.0)
                        ],
                        center: .center,
                        startRadius: clampedDiameter * 0.08,
                        endRadius: clampedDiameter * 0.56
                    )
                )
                .frame(width: clampedDiameter + 18, height: clampedDiameter + 18)

            // Piste de fond délicate
            Circle()
                .stroke(Color.bloomRoseBorder.opacity(0.75), lineWidth: clampedStroke)
                .frame(width: clampedDiameter, height: clampedDiameter)

            // Arc de progression avec dégradé angulaire et extrémités arrondies
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(
                    AppTheme.Gradients.cycleRing,
                    style: StrokeStyle(lineWidth: clampedStroke, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: clampedDiameter, height: clampedDiameter)
                .shadow(color: phaseAccent.opacity(0.28), radius: 8, x: 0, y: 4)

            // Contenu central typographique (serif + rounded)
            VStack(spacing: 4) {
                Image(systemName: phase.systemImage)
                    .font(.system(.callout, design: .rounded, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(phaseInk)

                Text(L10n.t("Day \(cycleDay)", fr: "Jour \(cycleDay)", lang: lang))
                    .font(AppTheme.Typography.heroNumber)
                    .foregroundStyle(Color.bloomTextPrimary)
                    .minimumScaleFactor(0.72)
                    .lineLimit(1)

                Text(L10n.t("of \(cycleLength)", fr: "sur \(cycleLength)", lang: lang))
                    .font(AppTheme.Typography.caption)
                    .foregroundStyle(Color.bloomTextSecondary)
            }
            .padding(.horizontal, 22)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            L10n.t(
                "\(phase.localizedShortName(lang: lang)), Day \(cycleDay) of \(cycleLength)",
                fr: "\(phase.localizedShortName(lang: lang)), Jour \(cycleDay) sur \(cycleLength)",
                lang: lang
            )
        )
        .onAppear {
            withAnimation(AppTheme.Motion.gentleSpring) {
                animatedProgress = targetProgress
            }
        }
        .onChange(of: targetProgress) { _, newValue in
            withAnimation(AppTheme.Motion.gentleSpring) {
                animatedProgress = newValue
            }
        }
    }
}

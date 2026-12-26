import Foundation

enum EvidenceTopic: CaseIterable, Identifiable, Sendable {
    case prediction
    case luteal
    case symptoms
    case pmdd
    case privacy
    case conception
    case healthKit
    case context
    case wellbeing
    case care

    var id: String { String(describing: self) }

    func content(lang: AppLanguage) -> InfoContent {
        switch self {
        case .prediction:
            return InfoContent(
                title: L10n.t("About this estimate", fr: "À propos de cette estimation", lang: lang),
                summary: L10n.t(
                    "Bloom refines one estimated date as you log periods. Natural cycle variation means the estimate can still change.",
                    fr: "Bloom affine une date estimée à mesure que vous enregistrez vos règles. La variation naturelle du cycle peut encore la modifier.",
                    lang: lang
                ),
                sourceTitle: "Human Reproduction · 2026",
                sourceURL: URL(string: "https://doi.org/10.1093/humrep/deag057")
            )
        case .luteal:
            return InfoContent(
                title: L10n.t("About the luteal phase", fr: "À propos de la phase lutéale", lang: lang),
                summary: L10n.t(
                    "The phase after ovulation is not always 14 days. Bloom estimates it from your history when possible.",
                    fr: "La phase après l’ovulation ne dure pas toujours 14 jours. Bloom l’estime à partir de votre historique quand c’est possible.",
                    lang: lang
                ),
                sourceTitle: "Human Reproduction · 2024",
                sourceURL: URL(string: "https://doi.org/10.1093/humrep/deae215")
            )
        case .symptoms:
            return InfoContent(
                title: L10n.t("About your trends", fr: "À propos de vos tendances", lang: lang),
                summary: L10n.t(
                    "This trend comes only from your entries. An association does not prove a cause.",
                    fr: "Cette tendance vient uniquement de vos saisies. Une association ne prouve pas une cause.",
                    lang: lang
                ),
                sourceTitle: "Reproductive Sciences · 2026",
                sourceURL: URL(string: "https://doi.org/10.1007/s43032-026-02264-8")
            )
        case .pmdd:
            return InfoContent(
                title: L10n.t("About symptom tracking", fr: "À propos du suivi des symptômes", lang: lang),
                summary: L10n.t(
                    "Medical assessment uses prospective tracking, often over two cycles. Bloom does not provide a diagnosis.",
                    fr: "L’avis médical s’appuie sur un suivi prospectif, souvent pendant deux cycles. Bloom ne pose pas de diagnostic.",
                    lang: lang
                ),
                sourceTitle: "Journal of Affective Disorders · 2024",
                sourceURL: URL(string: "https://doi.org/10.1016/j.jad.2024.01.066")
            )
        case .privacy:
            return InfoContent(
                title: L10n.t("Your data", fr: "Vos données", lang: lang),
                summary: L10n.t(
                    "Analysis stays on this device. You control export and deletion.",
                    fr: "Les analyses restent sur cet appareil. Vous contrôlez l’export et la suppression.",
                    lang: lang
                ),
                sourceTitle: "Oxford Open Digital Health · 2025",
                sourceURL: URL(string: "https://doi.org/10.1093/oodh/oqaf011")
            )
        case .conception:
            return InfoContent(
                title: L10n.t("About conception mode", fr: "À propos du mode conception", lang: lang),
                summary: L10n.t(
                    "Tracking helps observe your cycle, but cannot guarantee pregnancy.",
                    fr: "Le suivi aide à observer votre cycle, sans garantir une grossesse.",
                    lang: lang
                ),
                sourceTitle: "Fertility and Sterility · 2023",
                sourceURL: URL(string: "https://doi.org/10.1016/j.fertnstert.2023.02.005")
            )
        case .healthKit:
            return InfoContent(
                title: L10n.t("About Health import", fr: "À propos de l’import Santé", lang: lang),
                summary: L10n.t(
                    "Temperature can provide an extra clue. It does not confirm ovulation by itself.",
                    fr: "La température peut donner un indice supplémentaire. Elle ne confirme pas l’ovulation à elle seule.",
                    lang: lang
                ),
                sourceTitle: "Human Reproduction · 2025",
                sourceURL: URL(string: "https://doi.org/10.1093/humrep/deaf005")
            )
        case .context:
            return InfoContent(
                title: L10n.t("About your context", fr: "À propos de votre contexte", lang: lang),
                summary: L10n.t(
                    "Hormonal contraception, pregnancy and postpartum can make ovulation predictions irrelevant.",
                    fr: "Contraception hormonale, grossesse et post-partum peuvent rendre les prédictions d’ovulation non pertinentes.",
                    lang: lang
                ),
                sourceTitle: "BMC Women's Health · 2025",
                sourceURL: URL(string: "https://doi.org/10.1186/s12905-025-03812-1")
            )
        case .wellbeing:
            return InfoContent(
                title: L10n.t("About these suggestions", fr: "À propos de ces suggestions", lang: lang),
                summary: L10n.t(
                    "Exercise may reduce menstrual pain for some people. Suggestions are optional; choose what feels comfortable.",
                    fr: "L’exercice peut réduire les douleurs menstruelles chez certaines personnes. Les suggestions sont facultatives : choisissez ce qui vous convient.",
                    lang: lang
                ),
                sourceTitle: "Sports Medicine Open · 2024",
                sourceURL: URL(string: "https://doi.org/10.1186/s40798-024-00718-4")
            )
        case .care:
            return InfoContent(
                title: L10n.t("When to seek care", fr: "Quand consulter ?", lang: lang),
                summary: L10n.t(
                    "Persistent major cycle changes, heavy bleeding, intense pain or significant mood symptoms deserve professional advice.",
                    fr: "Un changement important et persistant du cycle, des saignements abondants, une douleur intense ou des symptômes psychiques importants méritent un avis professionnel.",
                    lang: lang
                ),
                sourceTitle: "CNGOF · 2023",
                sourceURL: URL(string: "https://doi.org/10.1016/j.ejogrb.2023.07.001")
            )
        }
    }
}

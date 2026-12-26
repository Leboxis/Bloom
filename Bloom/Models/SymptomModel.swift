import SwiftUI

enum SymptomCategory: String, CaseIterable, Codable, Identifiable, Sendable {
    case flow
    case pain
    case mood
    case energy
    case sleep
    case discharge
    case digestion
    case skinHair
    case appetite
    case libido
    case sexualActivity
    case alcoholStimulants
    case exercise
    case bodyRetention
    case dailyFactors

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .flow: return "drop.fill"
        case .pain: return "bolt.heart.fill"
        case .mood: return "face.smiling"
        case .energy: return "battery.75percent"
        case .sleep: return "moon.zzz.fill"
        case .discharge: return "humidity.fill"
        case .digestion: return "stomach"
        case .skinHair: return "sparkles"
        case .appetite: return "fork.knife"
        case .libido: return "flame.fill"
        case .sexualActivity: return "heart.fill"
        case .alcoholStimulants: return "wineglass.fill"
        case .exercise: return "figure.walk"
        case .bodyRetention: return "figure.stand"
        case .dailyFactors: return "calendar.badge.clock"
        }
    }

    var accentColor: Color {
        switch self {
        case .flow: return BloomColors.accentBleed
        case .pain: return BloomColors.accentDanger
        case .mood: return BloomColors.accentLuteal
        case .energy: return BloomColors.accentNote
        case .sleep: return BloomColors.accentPrefs
        case .discharge: return BloomColors.accentInfo
        case .digestion: return BloomColors.accentFertile
        case .skinHair: return BloomColors.accentIntimacy
        case .appetite: return BloomColors.accentNote
        case .libido: return BloomColors.accentIntimacy
        case .sexualActivity: return BloomColors.accentIntimacy
        case .alcoholStimulants: return BloomColors.accentLuteal
        case .exercise: return BloomColors.accentFertile
        case .bodyRetention: return BloomColors.accentInfo
        case .dailyFactors: return BloomColors.accentPrefs
        }
    }

    func title(lang: AppLanguage) -> String {
        switch self {
        case .flow: return L10n.t("Flow & Bleeding", fr: "Flux & Saignements", lang: lang)
        case .pain: return L10n.t("Pain & Cramps", fr: "Douleurs & Crampes", lang: lang)
        case .mood: return L10n.t("Mood", fr: "Humeur", lang: lang)
        case .energy: return L10n.t("Energy & Fatigue", fr: "Énergie & Fatigue", lang: lang)
        case .sleep: return L10n.t("Sleep", fr: "Sommeil", lang: lang)
        case .discharge: return L10n.t("Vaginal Discharge", fr: "Pertes vaginales", lang: lang)
        case .digestion: return L10n.t("Digestion & Gut", fr: "Digestion & Transit", lang: lang)
        case .skinHair: return L10n.t("Skin & Hair", fr: "Peau & Cheveux", lang: lang)
        case .appetite: return L10n.t("Appetite & Cravings", fr: "Appétit & Envies", lang: lang)
        case .libido: return L10n.t("Libido", fr: "Libido", lang: lang)
        case .sexualActivity: return L10n.t("Sexual Activity", fr: "Activité sexuelle", lang: lang)
        case .alcoholStimulants: return L10n.t("Alcohol & Stimulants", fr: "Alcool & Stimulants", lang: lang)
        case .exercise: return L10n.t("Physical Activity", fr: "Activité physique", lang: lang)
        case .bodyRetention: return L10n.t("Body & Retention", fr: "Corps & Rétention", lang: lang)
        case .dailyFactors: return L10n.t("Daily Factors", fr: "Facteurs du quotidien", lang: lang)
        }
    }

    var symptoms: [SymptomType] {
        SymptomType.allCases.filter { $0.category == self }
    }
}

/// 83 symptoms, moods, and daily lifestyle factors across 15 indicators.
/// Raw values preserve full backwards compatibility with v1.0.4 saved JSON records.
enum SymptomType: String, CaseIterable, Codable, Identifiable, Sendable {
    // 1. Flow & Bleeding (6)
    case lightFlow = "Light flow"
    case mediumFlow = "Medium flow"
    case heavyFlow = "Heavy flow"
    case extraHeavyFlow = "Extra heavy flow"
    case spotting = "Spotting"
    case bloodClots = "Blood clots"

    // 2. Pain & Cramps (7)
    case cramps = "Cramps"
    case lowerBackPain = "Lower back pain"
    case breastTenderness = "Breast tenderness"
    case headache = "Headache"
    case migraine = "Migraine"
    case ovulationPain = "Ovulation pain"
    case jointPain = "Joint pain"

    // 3. Mood (10)
    case calm = "Calm"
    case happy = "Happy"
    case upbeat = "Upbeat"
    case sensitive = "Sensitive"
    case anxious = "Anxious"
    case irritable = "Irritable"
    case feelingLow = "Feeling low"
    case moodSwings = "Mood swings"
    case stressed = "Stressed"
    case peaceful = "Peaceful"

    // 4. Energy & Fatigue (5)
    case highEnergy = "High energy"
    case steadyEnergy = "Steady energy"
    case lowEnergy = "Low energy/fatigue"
    case exhausted = "Exhausted"
    case afternoonSlump = "Afternoon slump"

    // 5. Sleep (6)
    case restfulSleep = "Restful sleep"
    case insomnia = "Insomnia"
    case nightWakings = "Night wakings"
    case disruptedSleep = "Disrupted sleep"
    case vividDreams = "Vivid dreams"
    case nap = "Nap"

    // 6. Vaginal Discharge (6)
    case dryDischarge = "No discharge / Dry"
    case stickyDischarge = "Sticky"
    case creamyDischarge = "Creamy"
    case eggWhiteDischarge = "Egg white (fertile)"
    case wateryDischarge = "Watery"
    case unusualDischarge = "Unusual discharge"

    // 7. Digestion & Gut (6)
    case bloating = "Bloating"
    case nausea = "Nausea"
    case constipation = "Constipation"
    case diarrhea = "Diarrhea"
    case heartburn = "Heartburn"
    case stomachAche = "Stomach ache"

    // 8. Skin & Hair (5)
    case clearSkin = "Clear skin"
    case acne = "Acne"
    case oilySkin = "Oily skin"
    case drySkin = "Dry skin"
    case oilyHair = "Oily hair"

    // 9. Appetite & Cravings (5)
    case cravings = "Cravings"
    case sweetCravings = "Sweet cravings"
    case saltyCravings = "Salty cravings"
    case highAppetite = "Increased appetite"
    case lowAppetite = "Loss of appetite"

    // 10. Libido (3)
    case highLibido = "High libido"
    case normalLibido = "Normal libido"
    case lowLibido = "Low libido"

    // 11. Sexual Activity (5)
    case protectedSex = "Protected sex"
    case unprotectedSex = "Unprotected sex"
    case nonPenetrative = "Intimacy (non-penetrative)"
    case orgasm = "Orgasm"
    case painfulSex = "Pain during sex"

    // 12. Alcohol & Stimulants (4)
    case alcohol = "Alcohol"
    case highCaffeine = "High caffeine"
    case smoking = "Tobacco / Nicotine"
    case wellHydrated = "Well hydrated"

    // 13. Physical Activity (5)
    case walking = "Walking"
    case yogaPilates = "Yoga / Pilates"
    case cardioRun = "Running / Cardio"
    case strengthTraining = "Strength training"
    case restDay = "Rest day"

    // 14. Body & Retention (5)
    case waterRetention = "Water retention"
    case heavyLegs = "Heavy legs"
    case hotFlashes = "Hot flashes"
    case chills = "Chills"
    case dizziness = "Dizziness"

    // 15. Daily Factors (5)
    case travel = "Travel"
    case illness = "Illness / Fever"
    case medication = "Medication"
    case workStress = "Work stress"
    case other = "Other"

    var id: String { rawValue }

    var category: SymptomCategory {
        switch self {
        case .lightFlow, .mediumFlow, .heavyFlow, .extraHeavyFlow, .spotting, .bloodClots:
            return .flow
        case .cramps, .lowerBackPain, .breastTenderness, .headache, .migraine, .ovulationPain, .jointPain:
            return .pain
        case .calm, .happy, .upbeat, .sensitive, .anxious, .irritable, .feelingLow, .moodSwings, .stressed, .peaceful:
            return .mood
        case .highEnergy, .steadyEnergy, .lowEnergy, .exhausted, .afternoonSlump:
            return .energy
        case .restfulSleep, .insomnia, .nightWakings, .disruptedSleep, .vividDreams, .nap:
            return .sleep
        case .dryDischarge, .stickyDischarge, .creamyDischarge, .eggWhiteDischarge, .wateryDischarge, .unusualDischarge:
            return .discharge
        case .bloating, .nausea, .constipation, .diarrhea, .heartburn, .stomachAche:
            return .digestion
        case .clearSkin, .acne, .oilySkin, .drySkin, .oilyHair:
            return .skinHair
        case .cravings, .sweetCravings, .saltyCravings, .highAppetite, .lowAppetite:
            return .appetite
        case .highLibido, .normalLibido, .lowLibido:
            return .libido
        case .protectedSex, .unprotectedSex, .nonPenetrative, .orgasm, .painfulSex:
            return .sexualActivity
        case .alcohol, .highCaffeine, .smoking, .wellHydrated:
            return .alcoholStimulants
        case .walking, .yogaPilates, .cardioRun, .strengthTraining, .restDay:
            return .exercise
        case .waterRetention, .heavyLegs, .hotFlashes, .chills, .dizziness:
            return .bodyRetention
        case .travel, .illness, .medication, .workStress, .other:
            return .dailyFactors
        }
    }

    private var inclusiveFrenchTitle: String? {
        switch self {
        case .happy: "Bonne humeur"
        case .upbeat: "Optimisme"
        case .sensitive: "Sensibilité"
        case .anxious: "Anxiété"
        case .stressed: "Stress"
        case .peaceful: "Apaisement"
        case .highEnergy: "Énergie élevée"
        case .exhausted: "Épuisement"
        default: nil
        }
    }

    func localizedTitle(lang: AppLanguage) -> String {
        if lang == .frInclusive, let title = inclusiveFrenchTitle {
            return title
        }
        guard lang.isFrench else { return rawValue }
        switch self {
        case .lightFlow: return "Flux léger"
        case .mediumFlow: return "Flux moyen"
        case .heavyFlow: return "Flux abondant"
        case .extraHeavyFlow: return "Flux très abondant"
        case .spotting: return "Spotting"
        case .bloodClots: return "Caillots"

        case .cramps: return "Crampes"
        case .lowerBackPain: return "Douleurs lombaires"
        case .breastTenderness: return "Seins sensibles"
        case .headache: return "Maux de tête"
        case .migraine: return "Migraine"
        case .ovulationPain: return "Douleur d’ovulation"
        case .jointPain: return "Douleurs articulaires"

        case .calm: return "Calme"
        case .happy: return "Heureuse"
        case .upbeat: return "Optimiste"
        case .sensitive: return "Sensible"
        case .anxious: return "Anxieuse"
        case .irritable: return "Irritable"
        case .feelingLow: return "Moral bas"
        case .moodSwings: return "Sautes d’humeur"
        case .stressed: return "Stressée"
        case .peaceful: return "Apaisée"

        case .highEnergy: return "Pleine d’énergie"
        case .steadyEnergy: return "Énergie stable"
        case .lowEnergy: return "Fatigue"
        case .exhausted: return "Épuisée"
        case .afternoonSlump: return "Coup de barre"

        case .restfulSleep: return "Sommeil réparateur"
        case .insomnia: return "Insomnie"
        case .nightWakings: return "Réveils nocturnes"
        case .disruptedSleep: return "Sommeil agité"
        case .vividDreams: return "Rêves intenses"
        case .nap: return "Sieste"

        case .dryDischarge: return "Aucune / Sèche"
        case .stickyDischarge: return "Collantes"
        case .creamyDischarge: return "Crémeuses"
        case .eggWhiteDischarge: return "Blanc d’œuf (fertile)"
        case .wateryDischarge: return "Aqueuses"
        case .unusualDischarge: return "Inhabituelles"

        case .bloating: return "Ballonnements"
        case .nausea: return "Nausées"
        case .constipation: return "Constipation"
        case .diarrhea: return "Diarrhée"
        case .heartburn: return "Brûlures d’estomac"
        case .stomachAche: return "Maux d’estomac"

        case .clearSkin: return "Peau nette"
        case .acne: return "Acné"
        case .oilySkin: return "Peau grasse"
        case .drySkin: return "Peau sèche"
        case .oilyHair: return "Cheveux gras"

        case .cravings: return "Fringales"
        case .sweetCravings: return "Envie de sucré"
        case .saltyCravings: return "Envie de salé"
        case .highAppetite: return "Appétit augmenté"
        case .lowAppetite: return "Perte d’appétit"

        case .highLibido: return "Libido élevée"
        case .normalLibido: return "Libido normale"
        case .lowLibido: return "Libido basse"

        case .protectedSex: return "Rapport protégé"
        case .unprotectedSex: return "Rapport non protégé"
        case .nonPenetrative: return "Intimité douce"
        case .orgasm: return "Orgasme"
        case .painfulSex: return "Douleur pendant le rapport"

        case .alcohol: return "Alcool"
        case .highCaffeine: return "Caféine élevée"
        case .smoking: return "Tabac / Nicotine"
        case .wellHydrated: return "Bonne hydratation"

        case .walking: return "Marche"
        case .yogaPilates: return "Yoga / Pilates"
        case .cardioRun: return "Course / Cardio"
        case .strengthTraining: return "Renforcement"
        case .restDay: return "Jour de repos"

        case .waterRetention: return "Rétention d’eau"
        case .heavyLegs: return "Jambes lourdes"
        case .hotFlashes: return "Bouffées de chaleur"
        case .chills: return "Frissons"
        case .dizziness: return "Vertiges"

        case .travel: return "Voyage"
        case .illness: return "Maladie / Fièvre"
        case .medication: return "Médicament"
        case .workStress: return "Stress pro"
        case .other: return "Autre"
        }
    }
}

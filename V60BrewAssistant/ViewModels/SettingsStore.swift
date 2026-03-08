import SwiftUI

// MARK: - SettingsStore

@MainActor
final class SettingsStore: ObservableObject {

    // MARK: Persisted preferences
    @Published var isDarkMode: Bool {
        didSet { UserDefaults.standard.set(isDarkMode, forKey: "isDarkMode") }
    }
    @Published var appLanguage: String {
        didSet { UserDefaults.standard.set(appLanguage, forKey: "appLanguage") }
    }

    init() {
        isDarkMode   = UserDefaults.standard.bool(forKey: "isDarkMode")           // default: false
        appLanguage  = UserDefaults.standard.string(forKey: "appLanguage") ?? "en"
    }

    // MARK: Derived helpers

    var isArabic: Bool { appLanguage == "ar" }

    var layoutDirection: LayoutDirection { isArabic ? .rightToLeft : .leftToRight }

    var preferredColorScheme: ColorScheme? { isDarkMode ? .dark : .light }

    // MARK: - Localisation

    func t(_ key: String) -> String {
        Self.strings[appLanguage]?[key] ?? Self.strings["en"]?[key] ?? key
    }

    func localizedStageName(_ name: String) -> String {
        switch name {
        case "Bloom":       return t("stage.bloom")
        case "First Pour":  return t("stage.firstPour")
        case "Second Pour": return t("stage.secondPour")
        case "Final Pour":  return t("stage.finalPour")
        default:            return name
        }
    }

    func localizedStageInstruction(_ name: String, isIced: Bool) -> String {
        if isArabic {
            switch name {
            case "Bloom":
                return "اصب ببطء وبشكل متساوٍ لترطيب الحبوب. ابدأ من المركز نحو الخارج."
            case "First Pour":
                return "اصب بحركة دائرية بطيئة من المركز نحو الخارج."
            case "Second Pour":
                return "استمر بالصب بحركة دائرية. حافظ على تشبع الحبوب."
            case "Final Pour":
                return isIced
                    ? "أضف الماء الساخن المتبقي. سيقطر على الثلج في الأسفل."
                    : "أضف الماء المتبقي. أوقف الصب وانتظر التصفية الكاملة."
            default: return name
            }
        }
        // English fallback
        switch name {
        case "Bloom":
            return "Pour slowly and evenly to wet all grounds. Start in the center, spiral outward."
        case "First Pour":
            return "Pour in a slow, steady circular motion from center outward."
        case "Second Pour":
            return "Continue pouring in a circular motion. Keep the bed saturated."
        case "Final Pour":
            return isIced
                ? "Add remaining hot water. The brew will drip onto the ice below."
                : "Add remaining water. Stop pouring and allow full drawdown."
        default: return name
        }
    }

    // MARK: - Translation dictionary

    // swiftlint:disable type_body_length
    static let strings: [String: [String: String]] = [

        // ── English ──────────────────────────────────────────────────────────
        "en": [
            // Shared
            "app.name":    "PerfectDrip",
            "app.tagline": "Pour-over assistant",

            // Home
            "home.myProfiles":          "My Profiles",
            "home.new":                 "New",
            "home.createFirst":         "Create your first profile",
            "home.createFirstSub":      "Save custom ratio, temp and bloom settings",
            "home.brewByWater":         "Brew by Water Amount",
            "home.brewByWaterSub":      "Enter grams of water",
            "home.brewByCups":          "Brew by Cups",
            "home.brewByCupsSub":       "Select number of people",
            "home.history":             "Brew History",
            "home.settings":            "Settings",

            // Input
            "input.titleWater":         "Water Amount",
            "input.titleCups":          "Number of Cups",
            "input.waterAmount":        "Water amount",
            "input.waterRange":         "200g – 1200g",
            "input.waterPlaceholder":   "e.g. 400",
            "input.cups":               "Number of cups",
            "input.person":             "person",
            "input.people":             "people",
            "input.ratio":              "Ratio",
            "input.calculate":          "Calculate Recipe",
            "input.profileActive":      "Profile active",
            "input.icedBreakdown":      "Iced Brew Breakdown",
            "input.hotWater":           "hot water",
            "input.ice":                "ice",
            "input.ratioIced":          "Iced",
            "input.ratioStrong":        "Strong",
            "input.ratioStandard":      "Standard",
            "input.ratioLight":         "Light",
            "input.peopleHeader":       "People",
            "input.waterHeader":        "Water",
            "input.coffeeHeader":       "Coffee",

            // Results
            "results.title":            "Your Brew",
            "results.coffee":           "Coffee",
            "results.water":            "Water",
            "results.hotWater":         "Hot Water",
            "results.ice":              "Ice",
            "results.ratio":            "Ratio",
            "results.brewTime":         "Brew Time",
            "results.pourStages":       "Pour Stages",
            "results.pourTo":           "Pour to",
            "results.grind":            "Grind",
            "results.filter":           "Filter",
            "results.filterValue":      "V60 Paper",
            "results.grindValue":       "Medium–Coarse",
            "results.startBrewing":     "Start Brewing",
            "results.servingVessel":    "in serving vessel",
            "results.noRecipe":         "No recipe calculated",
            "results.icedNote":         "Place %@ of ice in your serving vessel first. Brew %@ of hot water directly onto the ice.",

            // Brew Guide
            "guide.title":              "Brew Guide",
            "guide.readyTitle":         "Ready to brew",
            "guide.stop":               "Stop",
            "guide.stopAlert":          "Stop brewing?",
            "guide.stopAlertMsg":       "Your brew progress will be lost.",
            "guide.continue":           "Continue",
            "guide.checklist1":         "Rinse V60 filter with hot water",
            "guide.checklist2":         "Add ground coffee to filter",
            "guide.checklist3":         "Heat water to 93–96°C",
            "guide.checklistIce":       "Add %@ of ice to your serving vessel",
            "guide.checklist4":         "Place on scale, tare to zero",
            "guide.schedule":           "Brew Schedule",
            "guide.startTimer":         "Start Timer",
            "guide.pourNow":            "Pour Now!",
            "guide.remaining":          "remaining",
            "guide.water":              "water",
            "guide.now":                "NOW",
            "guide.nextStage":          "Next: %@ at %@",
            "guide.finalPour":          "Final pour — then drawdown",
            "guide.complete":           "Brew Complete",
            "guide.drawdown":           "Allow remaining water to drawdown fully before serving.",
            "guide.rateBrew":           "Rate This Brew",
            "guide.done":               "Done",
            "guide.howWas":             "How was the brew?",
            "guide.saveRating":         "Save Rating",
            "guide.skip":               "Skip",
            "guide.rateTitle":          "Rate Brew",

            // History
            "history.title":            "Brew History",
            "history.close":            "Close",
            "history.clearAll":         "Clear All",
            "history.clearAlert":       "Clear all history?",
            "history.empty":            "No brews yet",
            "history.emptySub":         "Your brew history will appear here.",
            "history.water":            "Water",
            "history.coffee":           "Coffee",

            // Profile Editor
            "profile.newTitle":         "New Profile",
            "profile.editTitle":        "Edit Profile",
            "profile.name":             "Profile Name",
            "profile.namePlaceholder":  "e.g. Morning Light",
            "profile.recipe":           "Recipe",
            "profile.ratio":            "Ratio",
            "profile.iced":             "Iced Method",
            "profile.icedNote":         "60% hot water brewed over 40% ice. Coffee weight uses hot water portion only.",
            "profile.water":            "Water",
            "profile.temperature":      "Temperature",
            "profile.tempNote":         "Light roasts: 94–96°C · Dark roasts: 88–92°C",
            "profile.bloom":            "Bloom",
            "profile.bloomDuration":    "Duration",
            "profile.bloomWater":       "Water",
            "profile.bloomNote":        "Fresh beans need a longer bloom (45–60s). Bloom water is typically 2–3× the coffee weight.",
            "profile.notes":            "Notes",
            "profile.notesPlaceholder": "Optional notes about beans, grind, etc.",
            "profile.preview":          "Preview",
            "profile.save":             "Save",
            "profile.cancel":           "Cancel",
            "profile.edit":             "Edit Profile",
            "profile.delete":           "Delete",
            "profile.coffeeMultiplier": "%.1f× coffee",

            // Settings
            "settings.title":           "Settings",
            "settings.appearance":      "Appearance",
            "settings.darkMode":        "Dark Mode",
            "settings.language":        "Language",
            "settings.english":         "English",
            "settings.arabic":          "العربية",
            "settings.about":           "About",
            "settings.version":         "Version",

            // Stages
            "stage.bloom":              "Bloom",
            "stage.firstPour":          "First Pour",
            "stage.secondPour":         "Second Pour",
            "stage.finalPour":          "Final Pour",

            // Bean Stash
            "bean.stash":               "Bean Stash",
            "bean.stashSub":            "Your coffee collection",
            "bean.empty":               "No beans yet",
            "bean.emptySub":            "Add beans from your coffee bag photos",
            "bean.addBean":             "Add Bean",
            "bean.editBean":            "Edit Bean",
            "bean.roaster":             "Roaster",
            "bean.name":                "Bean Name",
            "bean.origin":              "Origin",
            "bean.process":             "Process",
            "bean.roastLevel":          "Roast Level",
            "bean.flavorNotes":         "Flavor Notes",
            "bean.altitude":            "Altitude",
            "bean.variety":             "Variety",
            "bean.roastDate":           "Roast Date",
            "bean.notes":               "Notes",
            "bean.photo":               "Photo",
            "bean.scanBag":             "Scan Coffee Bag",
            "bean.scanning":            "Scanning...",
            "bean.scanSuccess":         "Fields filled!",
            "bean.camera":              "Take Photo",
            "bean.library":             "Photo Library",
            "bean.removePhoto":         "Remove Photo",
            "bean.light":               "Light",
            "bean.medium":              "Medium",
            "bean.dark":                "Dark",
            "bean.washed":              "Washed",
            "bean.natural":             "Natural",
            "bean.honey":               "Honey",
            "bean.anaerobic":           "Anaerobic",
            "bean.wetHulled":           "Wet Hulled",
            "bean.other":               "Other",
            "bean.flavorHint":          "e.g. Blueberry, Chocolate, Caramel",
            "bean.altitudePlaceholder": "e.g. 1800m",
            "bean.notesPlaceholder":    "Grind size, brewing notes…",
            "bean.originPlaceholder":   "e.g. Ethiopia",
            "bean.roasterPlaceholder":  "e.g. Onyx Coffee Lab",
            "bean.namePlaceholder":     "e.g. Guji Natural",
            "bean.varietyPlaceholder":  "e.g. Gesha, Bourbon",
            "bean.linkBean":            "Coffee Beans",
            "bean.selectBean":          "Select Bean",
            "bean.noBeans":             "No beans in stash",
            "bean.noBean":              "None",
            "bean.delete":              "Delete Bean",
        ],

        // ── Arabic ───────────────────────────────────────────────────────────
        "ar": [
            // Shared
            "app.name":    "PerfectDrip",
            "app.tagline": "مساعد القهوة المصبوبة",

            // Home
            "home.myProfiles":          "ملفاتي",
            "home.new":                 "جديد",
            "home.createFirst":         "أنشئ ملفك الأول",
            "home.createFirstSub":      "احفظ النسبة ودرجة الحرارة وإعدادات البلوم",
            "home.brewByWater":         "تحضير حسب كمية الماء",
            "home.brewByWaterSub":      "أدخل كمية الماء بالغرام",
            "home.brewByCups":          "تحضير حسب عدد الأكواب",
            "home.brewByCupsSub":       "اختر عدد الأشخاص",
            "home.history":             "سجل التحضير",
            "home.settings":            "الإعدادات",

            // Input
            "input.titleWater":         "كمية الماء",
            "input.titleCups":          "عدد الأكواب",
            "input.waterAmount":        "كمية الماء",
            "input.waterRange":         "200 غ – 1200 غ",
            "input.waterPlaceholder":   "مثال: 400",
            "input.cups":               "عدد الأكواب",
            "input.person":             "شخص",
            "input.people":             "أشخاص",
            "input.ratio":              "النسبة",
            "input.calculate":          "احسب الوصفة",
            "input.profileActive":      "ملف نشط",
            "input.icedBreakdown":      "تفاصيل القهوة المثلجة",
            "input.hotWater":           "ماء ساخن",
            "input.ice":                "ثلج",
            "input.ratioIced":          "مثلج",
            "input.ratioStrong":        "قوي",
            "input.ratioStandard":      "عادي",
            "input.ratioLight":         "خفيف",
            "input.peopleHeader":       "أشخاص",
            "input.waterHeader":        "ماء",
            "input.coffeeHeader":       "قهوة",

            // Results
            "results.title":            "وصفتك",
            "results.coffee":           "قهوة",
            "results.water":            "ماء",
            "results.hotWater":         "ماء ساخن",
            "results.ice":              "ثلج",
            "results.ratio":            "النسبة",
            "results.brewTime":         "وقت التحضير",
            "results.pourStages":       "مراحل الصب",
            "results.pourTo":           "اصب حتى",
            "results.grind":            "الطحن",
            "results.filter":           "الفلتر",
            "results.filterValue":      "ورق V60",
            "results.grindValue":       "متوسط خشن",
            "results.startBrewing":     "ابدأ التحضير",
            "results.servingVessel":    "في وعاء التقديم",
            "results.noRecipe":         "لم يتم احتساب وصفة",
            "results.icedNote":         "ضع %@ من الثلج في وعاء التقديم أولاً. اصب %@ من الماء الساخن مباشرة على الثلج.",

            // Brew Guide
            "guide.title":              "دليل التحضير",
            "guide.readyTitle":         "جاهز للتحضير",
            "guide.stop":               "إيقاف",
            "guide.stopAlert":          "إيقاف التحضير؟",
            "guide.stopAlertMsg":       "سيضيع تقدم التحضير.",
            "guide.continue":           "استمر",
            "guide.checklist1":         "اشطف فلتر V60 بالماء الساخن",
            "guide.checklist2":         "أضف القهوة المطحونة للفلتر",
            "guide.checklist3":         "سخن الماء حتى 93–96 درجة",
            "guide.checklistIce":       "أضف %@ من الثلج لوعاء التقديم",
            "guide.checklist4":         "ضع على الميزان واضبطه على الصفر",
            "guide.schedule":           "جدول التحضير",
            "guide.startTimer":         "ابدأ الموقت",
            "guide.pourNow":            "اصب الآن!",
            "guide.remaining":          "متبقي",
            "guide.water":              "ماء",
            "guide.now":                "الآن",
            "guide.nextStage":          "التالي: %@ عند %@",
            "guide.finalPour":          "الصبة الأخيرة — ثم الانتظار",
            "guide.complete":           "اكتمل التحضير",
            "guide.drawdown":           "اسمح للماء المتبقي بالنزول الكامل قبل التقديم.",
            "guide.rateBrew":           "قيّم تحضيرك",
            "guide.done":               "تم",
            "guide.howWas":             "كيف كان التحضير؟",
            "guide.saveRating":         "احفظ التقييم",
            "guide.skip":               "تخطَّ",
            "guide.rateTitle":          "تقييم التحضير",

            // History
            "history.title":            "سجل التحضير",
            "history.close":            "إغلاق",
            "history.clearAll":         "مسح الكل",
            "history.clearAlert":       "مسح كل السجل؟",
            "history.empty":            "لا توجد تحضيرات بعد",
            "history.emptySub":         "سيظهر سجل تحضيراتك هنا.",
            "history.water":            "ماء",
            "history.coffee":           "قهوة",

            // Profile Editor
            "profile.newTitle":         "ملف جديد",
            "profile.editTitle":        "تعديل الملف",
            "profile.name":             "اسم الملف",
            "profile.namePlaceholder":  "مثال: الإضاءة الصباحية",
            "profile.recipe":           "الوصفة",
            "profile.ratio":            "النسبة",
            "profile.iced":             "طريقة مثلجة",
            "profile.icedNote":         "60% ماء ساخن مع 40% ثلج. وزن القهوة يعتمد على كمية الماء الساخن فقط.",
            "profile.water":            "الماء",
            "profile.temperature":      "درجة الحرارة",
            "profile.tempNote":         "تحميص فاتح: 94–96 درجة · تحميص غامق: 88–92 درجة",
            "profile.bloom":            "البلوم",
            "profile.bloomDuration":    "المدة",
            "profile.bloomWater":       "الماء",
            "profile.bloomNote":        "الحبوب الطازجة تحتاج بلوم أطول (45–60 ثانية). ماء البلوم عادة 2–3 أضعاف وزن القهوة.",
            "profile.notes":            "ملاحظات",
            "profile.notesPlaceholder": "ملاحظات اختيارية عن الحبوب والطحن...",
            "profile.preview":          "معاينة",
            "profile.save":             "حفظ",
            "profile.cancel":           "إلغاء",
            "profile.edit":             "تعديل الملف",
            "profile.delete":           "حذف",
            "profile.coffeeMultiplier": "%.1f× قهوة",

            // Settings
            "settings.title":           "الإعدادات",
            "settings.appearance":      "المظهر",
            "settings.darkMode":        "الوضع الداكن",
            "settings.language":        "اللغة",
            "settings.english":         "English",
            "settings.arabic":          "العربية",
            "settings.about":           "حول التطبيق",
            "settings.version":         "الإصدار",

            // Stages
            "stage.bloom":              "البلوم",
            "stage.firstPour":          "الصبة الأولى",
            "stage.secondPour":         "الصبة الثانية",
            "stage.finalPour":          "الصبة الأخيرة",

            // Bean Stash
            "bean.stash":               "مخزن حبوب القهوة",
            "bean.stashSub":            "مجموعة حبوبك",
            "bean.empty":               "لا توجد حبوب بعد",
            "bean.emptySub":            "أضف حبوبك من صور أكياس القهوة",
            "bean.addBean":             "إضافة حبوب",
            "bean.editBean":            "تعديل الحبوب",
            "bean.roaster":             "المحمِّص",
            "bean.name":                "اسم الحبوب",
            "bean.origin":              "المصدر",
            "bean.process":             "طريقة المعالجة",
            "bean.roastLevel":          "درجة التحميص",
            "bean.flavorNotes":         "نكهات الحبوب",
            "bean.altitude":            "الارتفاع",
            "bean.variety":             "النوع",
            "bean.roastDate":           "تاريخ التحميص",
            "bean.notes":               "ملاحظات",
            "bean.photo":               "صورة",
            "bean.scanBag":             "مسح كيس القهوة",
            "bean.scanning":            "جارٍ المسح...",
            "bean.scanSuccess":         "تم ملء الحقول!",
            "bean.camera":              "التقط صورة",
            "bean.library":             "مكتبة الصور",
            "bean.removePhoto":         "إزالة الصورة",
            "bean.light":               "فاتح",
            "bean.medium":              "متوسط",
            "bean.dark":                "داكن",
            "bean.washed":              "مغسول",
            "bean.natural":             "طبيعي",
            "bean.honey":               "عسلي",
            "bean.anaerobic":           "لاهوائي",
            "bean.wetHulled":           "تقشير رطب",
            "bean.other":               "أخرى",
            "bean.flavorHint":          "مثال: توت أزرق، شوكولاتة، كراميل",
            "bean.altitudePlaceholder": "مثال: 1800 م",
            "bean.notesPlaceholder":    "درجة الطحن، ملاحظات التحضير...",
            "bean.originPlaceholder":   "مثال: إثيوبيا",
            "bean.roasterPlaceholder":  "مثال: Onyx Coffee Lab",
            "bean.namePlaceholder":     "مثال: Guji Natural",
            "bean.varietyPlaceholder":  "مثال: جيشا، بوربون",
            "bean.linkBean":            "حبوب القهوة",
            "bean.selectBean":          "اختر الحبوب",
            "bean.noBeans":             "لا توجد حبوب في المخزن",
            "bean.noBean":              "بلا تحديد",
            "bean.delete":              "حذف الحبوب",
        ]
    ]
}

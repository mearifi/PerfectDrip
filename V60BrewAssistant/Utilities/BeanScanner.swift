import Vision
import UIKit

// MARK: - Scan Result

struct BeanScanResult {
    var roaster: String     = ""
    var name: String        = ""
    var origin: String      = ""
    var process: ProcessType  = .washed
    var roastLevel: RoastLevel = .medium
    var flavorNotes: [String] = []
    var altitude: String    = ""
    var variety: String     = ""

    var hasUsefulContent: Bool {
        !roaster.isEmpty || !name.isEmpty || !origin.isEmpty || !flavorNotes.isEmpty
    }
}

// MARK: - BeanScanner

final class BeanScanner {

    // MARK: - Known Coffee Origins

    private static let origins: [String] = [
        "Ethiopia", "Kenya", "Colombia", "Guatemala", "Brazil", "Yemen",
        "Costa Rica", "Honduras", "El Salvador", "Panama", "Peru",
        "Rwanda", "Burundi", "Uganda", "Tanzania", "Indonesia", "Sumatra",
        "Java", "Sulawesi", "Papua New Guinea", "Vietnam", "Laos",
        "Mexico", "Nicaragua", "Bolivia", "Ecuador", "India", "Jamaica",
        "Hawaii", "Cameroon", "Malawi", "Zambia", "Myanmar", "Philippines",
        "Democratic Republic of Congo"
    ]

    // MARK: - Process Keywords

    private static let processKeywords: [(ProcessType, [String])] = [
        (.anaerobic, ["anaerobic", "lactic", "carbonic maceration"]),
        (.honey,     ["honey", "pulped natural", "semi-washed", "semi washed"]),
        (.natural,   ["natural", "dry process", "dry-process", "sundried", "sun-dried", "sun dried"]),
        (.wetHulled, ["wet hulled", "giling basah", "semi-dry"]),
        (.washed,    ["washed", "wet process", "wet-process", "fully washed"])
    ]

    // MARK: - Roast Level Keywords

    private static let roastKeywords: [(RoastLevel, [String])] = [
        (.dark,   ["dark roast", "dark-roast", "french roast", "italian roast",
                   "espresso roast", "vienna roast", "full city+"]),
        (.medium, ["medium roast", "medium-roast", "city roast", "full city",
                   "city+ roast", "medium-dark"]),
        (.light,  ["light roast", "light-roast", "lightly roasted", "blonde",
                   "cinnamon roast", "new england"])
    ]

    // MARK: - Flavor Keywords

    private static let flavorKeywords: [String] = [
        "blueberry", "raspberry", "strawberry", "blackberry", "cherry",
        "peach", "apricot", "mango", "pineapple", "passionfruit",
        "lychee", "melon", "grape", "plum", "nectarine",
        "citrus", "lemon", "orange", "grapefruit", "lime",
        "floral", "jasmine", "rose", "lavender", "bergamot", "elderflower",
        "dark chocolate", "milk chocolate", "chocolate", "cocoa",
        "caramel", "toffee", "brown sugar", "honey", "maple",
        "vanilla", "hazelnut", "almond", "walnut", "pecan",
        "molasses", "cinnamon", "clove", "nutmeg",
        "black tea", "green tea", "hibiscus",
        "red wine", "wine", "stone fruit", "tropical fruit",
        "dried fruit", "fig", "raisin", "prune", "dates",
        "butter", "cream", "yogurt", "biscuit",
        "brown butter", "toasted nut", "cola",
        "tamarind", "sugarcane", "syrup"
    ]

    // MARK: - Variety Names

    private static let varieties: [String] = [
        "Gesha", "Geisha", "Bourbon", "Typica", "SL28", "SL34", "Heirloom",
        "Caturra", "Catuai", "Maragogipe", "Pacamara", "Pacas",
        "Mundo Novo", "Obata", "Tupi", "Laurina", "Mocha",
        "Castillo", "Sidra", "Tabi", "Chiroso", "Lempira",
        "Pink Bourbon", "Yellow Bourbon", "Red Bourbon",
        "Wush Wush", "Eugenioides", "74110", "74112", "74158",
        "Kent", "S795", "Ruiru 11", "Batian", "Catimor",
        "Sarchimor", "Timor Hybrid", "Maracaturra"
    ]

    // MARK: - Main OCR Entry Point

    static func scan(image: UIImage) async -> BeanScanResult {
        return await Task.detached(priority: .userInitiated) {
            guard let cgImage = image.cgImage else { return BeanScanResult() }

            var recognizedLines: [String] = []

            let request = VNRecognizeTextRequest { req, _ in
                guard let observations = req.results as? [VNRecognizedTextObservation] else { return }
                recognizedLines = observations.compactMap { $0.topCandidates(1).first?.string }
            }
            request.recognitionLevel    = .accurate
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            try? handler.perform([request])

            return parse(lines: recognizedLines)
        }.value
    }

    // MARK: - Text Parsing

    private static func parse(lines: [String]) -> BeanScanResult {
        var result = BeanScanResult()

        let combined = lines.joined(separator: " ").lowercased()
        let allText  = lines.joined(separator: "\n")

        // ── Roaster / Name heuristic ──────────────────────────────────────
        // First non-trivial line → roaster, second → bean name
        let meaningful = lines
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && $0.count > 2 }

        if meaningful.count >= 1 { result.roaster = meaningful[0] }
        if meaningful.count >= 2 { result.name    = meaningful[1] }

        // ── Origin ────────────────────────────────────────────────────────
        for origin in origins where combined.contains(origin.lowercased()) {
            result.origin = origin
            break
        }

        // ── Process ───────────────────────────────────────────────────────
        outer: for (processType, keywords) in processKeywords {
            for kw in keywords where combined.contains(kw) {
                result.process = processType
                break outer
            }
        }

        // ── Roast Level ───────────────────────────────────────────────────
        outerRoast: for (roastLevel, keywords) in roastKeywords {
            for kw in keywords where combined.contains(kw) {
                result.roastLevel = roastLevel
                break outerRoast
            }
        }

        // ── Flavor Notes ──────────────────────────────────────────────────
        var detected: [String] = []
        for flavor in flavorKeywords where combined.contains(flavor) && !detected.contains(flavor.capitalized) {
            detected.append(flavor.capitalized)
        }
        result.flavorNotes = detected

        // ── Altitude — e.g. "1800m", "1600–2000 masl" ────────────────────
        let altPattern = #"(\d{3,5})\s*(?:[-–]\s*\d{3,5})?\s*(?:m|masl|meters?)"#
        if let range = allText.range(of: altPattern,
                                     options: [.regularExpression, .caseInsensitive]) {
            result.altitude = String(allText[range])
        }

        // ── Variety ───────────────────────────────────────────────────────
        for variety in varieties where combined.contains(variety.lowercased()) {
            result.variety = variety
            break
        }

        return result
    }
}

import Foundation

enum CleanSafety: String, CaseIterable, Identifiable, Codable {
    case safe
    case careful
    case large

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .safe: return "safety.safe"
        case .careful: return "safety.careful"
        case .large: return "safety.large"
        }
    }

    var detailKey: String {
        switch self {
        case .safe: return "safety.safe.detail"
        case .careful: return "safety.careful.detail"
        case .large: return "safety.large.detail"
        }
    }

    var title: String {
        L10n.text(titleKey)
    }

    var detail: String {
        L10n.text(detailKey)
    }

    var colorName: String {
        switch self {
        case .safe: return "green"
        case .careful: return "orange"
        case .large: return "red"
        }
    }
}

struct CleanItem: Identifiable, Hashable {
    let id: String
    let name: String
    let category: String
    let path: String
    let safety: CleanSafety
    let note: String
    var sizeBytes: Int64
    var exists: Bool
    var selected: Bool
    var isScanning: Bool
    var error: String?

    func sizeText(language: AppLanguage = .system) -> String {
        if isScanning { return L10n.text("status.scanning.short", language: language) }
        if !exists { return L10n.text("status.missing", language: language) }
        if let error {
            return error == "error.cannot.measure"
                ? L10n.text(error, language: language)
                : error
        }
        return ByteCountFormatter.string(fromByteCount: sizeBytes, countStyle: .file)
    }

    var sizeText: String { sizeText() }
}

struct CleanCategory: Identifiable {
    let id: String
    let title: String
    let icon: String
    var items: [CleanItem]
}

struct DiskInfo {
    var total: Int64
    var free: Int64
    var used: Int64

    var usedRatio: Double {
        guard total > 0 else { return 0 }
        return Double(used) / Double(total)
    }

    var freeText: String {
        ByteCountFormatter.string(fromByteCount: free, countStyle: .file)
    }

    var usedText: String {
        ByteCountFormatter.string(fromByteCount: used, countStyle: .file)
    }

    var totalText: String {
        ByteCountFormatter.string(fromByteCount: total, countStyle: .file)
    }
}

struct CleanResult {
    let freedBytes: Int64
    let successCount: Int
    let failCount: Int
    let messages: [String]
}

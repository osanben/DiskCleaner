import AppKit
import SwiftUI

struct ContentView: View {
    @AppStorage("appLanguage") private var languageRawValue = AppLanguage.system.rawValue
    @StateObject private var model = CleanerViewModel()

    private var selectedLanguage: AppLanguage {
        AppLanguage(rawValue: languageRawValue) ?? .system
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            toolbar
            Divider()
            listArea
            Divider()
            footer
        }
        .frame(minWidth: 920, minHeight: 640)
        .background(Color(nsColor: .windowBackgroundColor))
        .alert(model.localized("confirm.title"), isPresented: $model.showConfirm) {
            Button(model.localized("button.cancel"), role: .cancel) {}
            Button(model.localized("button.start.clean"), role: .destructive) {
                model.performClean()
            }
        } message: {
            Text(model.confirmMessage)
        }
        .alert(model.localized("result.title"), isPresented: $model.showResult) {
            Button(model.localized("button.ok"), role: .cancel) {}
        } message: {
            Text(model.resultMessage)
        }
        .onAppear {
            model.setLanguage(selectedLanguage)
            model.refreshDisk()
            model.startScan()
        }
        .onChange(of: languageRawValue) { newValue in
            model.setLanguage(AppLanguage(rawValue: newValue) ?? .system)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Image(nsImage: NSApplication.shared.applicationIconImage)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 30, height: 30)
                    Text("DiskCleaner")
                        .font(.title2.bold())
                    Text(model.localized("app.subtitle"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Text(model.diskSubtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Picker("", selection: $languageRawValue) {
                ForEach(AppLanguage.allCases) { language in
                    Text(model.localized(language.titleKey)).tag(language.rawValue)
                }
            }
            .labelsHidden()
            .pickerStyle(.menu)
            .frame(width: 130)
            diskRing
        }
        .padding(16)
    }

    private var diskRing: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 10)
                Circle()
                    .trim(from: 0, to: model.disk.usedRatio)
                    .stroke(diskColor, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut, value: model.disk.usedRatio)
                VStack(spacing: 2) {
                    Text("\(Int(model.disk.usedRatio * 100))%")
                        .font(.headline.monospacedDigit())
                    Text(model.localized("disk.used"))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 72, height: 72)

            VStack(alignment: .leading, spacing: 4) {
                labelRow(model.localized("disk.free"), model.disk.freeText, .green)
                labelRow(model.localized("disk.used"), model.disk.usedText, .primary)
                labelRow(model.localized("disk.total"), model.disk.totalText, .secondary)
            }
            .font(.caption)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.primary.opacity(0.04)))
    }

    private func labelRow(_ title: String, _ value: String, _ color: Color) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
                .frame(width: 42, alignment: .leading)
            Text(value)
                .foregroundStyle(color)
                .fontWeight(.medium)
        }
    }

    private var diskColor: Color {
        let r = model.disk.usedRatio
        if r >= 0.95 { return .red }
        if r >= 0.85 { return .orange }
        return .blue
    }

    // MARK: - Toolbar

    private var toolbar: some View {
        HStack(spacing: 12) {
            Picker(model.localized("filter.label"), selection: $model.safetyFilter) {
                Text(model.localized("filter.all")).tag(CleanSafety?.none)
                ForEach(CleanSafety.allCases) { safety in
                    Text(model.localized(safety.titleKey)).tag(Optional(safety))
                }
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 320)

            Spacer()

            Text(model.localizedSelectedSummary)
                .font(.caption)
                .foregroundStyle(.secondary)

            Button {
                model.selectRecommended()
            } label: {
                Label(model.localized("button.recommended"), systemImage: "sparkles")
            }

            Button {
                model.selectNone()
            } label: {
                Text(model.localized("button.select.none"))
            }

            Button {
                model.refreshDisk()
                model.startScan()
            } label: {
                Label(
                    model.isScanning ? model.localized("status.scanning.short") : model.localized("button.rescan"),
                    systemImage: "arrow.clockwise"
                )
            }
            .disabled(model.isScanning || model.isCleaning)

            Button(role: .destructive) {
                model.prepareClean()
            } label: {
                Label(
                    model.isCleaning ? model.localized("status.cleaning") : model.localized("button.clean.selected"),
                    systemImage: "trash"
                )
            }
            .disabled(model.selectedCount == 0 || model.isScanning || model.isCleaning)
            .keyboardShortcut(.return, modifiers: [.command])
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    // MARK: - List

    private var listArea: some View {
        List {
            if model.isScanning {
                Section {
                    HStack {
                        ProgressView()
                            .controlSize(.small)
                        Text(model.localized("status.scanning.long"))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(model.scanProgressText)
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
            }

            ForEach(model.groupedCategories, id: \.title) { group in
                Section(model.localizedCatalog(group.title)) {
                    ForEach(group.items) { item in
                        itemRow(item)
                    }
                }
            }
        }
        .listStyle(.inset)
    }

    private func itemRow(_ item: CleanItem) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Toggle("", isOn: Binding(
                get: { model.isSelected(item.id) },
                set: { model.setSelected(item.id, $0) }
            ))
            .labelsHidden()
            .disabled(!item.exists || item.isScanning || item.sizeBytes == 0 || item.id == "downloads" || item.id == "wecom-messages")

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(model.localizedCatalog(item.name))
                        .font(.body.weight(.medium))
                    safetyBadge(item.safety)
                    if !item.exists {
                        Text(model.localized("status.missing"))
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color.gray.opacity(0.2)))
                    }
                }
                Text(item.path)
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
                if !item.note.isEmpty {
                    Text(model.localizedCatalog(item.note))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Text(item.sizeText(language: model.language))
                .font(.body.monospacedDigit().weight(.semibold))
                .foregroundStyle(sizeColor(item))
                .frame(minWidth: 88, alignment: .trailing)
        }
        .padding(.vertical, 4)
        .contextMenu {
            Button(model.localized("context.show.in.finder")) {
                NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: item.path)])
            }
            Button(model.localized("context.copy.path")) {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(item.path, forType: .string)
            }
        }
    }

    private func safetyBadge(_ safety: CleanSafety) -> some View {
        Text(model.localized(safety.titleKey))
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .foregroundStyle(badgeForeground(safety))
            .background(Capsule().fill(badgeBackground(safety)))
    }

    private func badgeForeground(_ s: CleanSafety) -> Color {
        switch s {
        case .safe: return .green
        case .careful: return .orange
        case .large: return .red
        }
    }

    private func badgeBackground(_ s: CleanSafety) -> Color {
        badgeForeground(s).opacity(0.15)
    }

    private func sizeColor(_ item: CleanItem) -> Color {
        if item.isScanning { return .secondary }
        if item.sizeBytes >= 5_000_000_000 { return .red }
        if item.sizeBytes >= 1_000_000_000 { return .orange }
        return .primary
    }

    // MARK: - Footer

    private var footer: some View {
        HStack {
            Image(systemName: "shield.lefthalf.filled")
                .foregroundStyle(.blue)
            Text(model.localized("footer.safety"))
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            if let lastFreedText = model.lastFreedText {
                Text(model.localizedFormat("footer.last.freed", lastFreedText))
                    .font(.caption)
                    .foregroundStyle(.green)
            }
        }
        .padding(12)
    }
}

// MARK: - ViewModel

@MainActor
final class CleanerViewModel: ObservableObject {
    @Published var items: [CleanItem] = CleanerEngine.makeCatalog()
    @Published var disk = CleanerEngine.diskInfo()
    @Published var isScanning = false
    @Published var isCleaning = false
    @Published var safetyFilter: CleanSafety? = nil
    @Published var showConfirm = false
    @Published var showResult = false
    @Published var confirmMessage = ""
    @Published var resultMessage = ""
    @Published var lastFreedText: String?
    @Published var scannedCount = 0
    @Published var language: AppLanguage = .system

    private var selection: [String: Bool] = [:]
    private var pendingCleanIDs: Set<String> = []

    var diskSubtitle: String {
        localizedFormat("disk.subtitle", disk.freeText, totalScannedSizeText)
    }

    var totalScannedSizeText: String {
        let sum = items.filter(\.exists).map(\.sizeBytes).reduce(0, +)
        return ByteCountFormatter.string(fromByteCount: sum, countStyle: .file)
    }

    private var currentTabItems: [CleanItem] {
        items.filter { item in
            guard let safetyFilter else { return true }
            return item.safety == safetyFilter
        }
    }

    var selectedCount: Int {
        currentTabItems.filter { isSelected($0.id) && $0.exists && $0.sizeBytes > 0 }.count
    }

    var selectedSizeText: String {
        let sum = currentTabItems.filter { isSelected($0.id) }.map(\.sizeBytes).reduce(0, +)
        return ByteCountFormatter.string(fromByteCount: sum, countStyle: .file)
    }

    var localizedSelectedSummary: String {
        localizedFormat("selection.summary", selectedCount, selectedSizeText)
    }

    var localizedTabTitle: String {
        guard let safetyFilter else { return localized("filter.all") }
        return localized(safetyFilter.titleKey)
    }

    var scanProgressText: String {
        let total = items.filter(\.exists).count
        return "\(scannedCount)/\(total)"
    }

    struct Group {
        let title: String
        let items: [CleanItem]
    }

    var groupedCategories: [Group] {
        let filtered = currentTabItems
        let cats = Dictionary(grouping: filtered, by: \.category)
        return cats.keys.sorted().map { key in
            let list = (cats[key] ?? []).sorted { $0.sizeBytes > $1.sizeBytes }
            return Group(title: key, items: list)
        }
        .sorted { a, b in
            a.items.map(\.sizeBytes).reduce(0, +) > b.items.map(\.sizeBytes).reduce(0, +)
        }
    }

    init() {
        for item in items {
            selection[item.id] = item.selected
        }
    }

    func setLanguage(_ language: AppLanguage) {
        self.language = language
    }

    func localized(_ key: String) -> String {
        L10n.text(key, language: language)
    }

    func localizedCatalog(_ source: String) -> String {
        L10n.catalog(source, language: language)
    }

    func localizedFormat(_ key: String, _ arguments: CVarArg...) -> String {
        L10n.format(key, language: language, arguments: arguments)
    }

    func isSelected(_ id: String) -> Bool {
        selection[id] ?? false
    }

    func setSelected(_ id: String, _ value: Bool) {
        selection[id] = value
        if let idx = items.firstIndex(where: { $0.id == id }) {
            items[idx].selected = value
        }
        objectWillChange.send()
    }

    func selectRecommended() {
        let currentIDs = Set(currentTabItems.map(\.id))
        for i in items.indices where currentIDs.contains(items[i].id) {
            let on = items[i].exists
                && items[i].sizeBytes > 0
                && (items[i].safety == .safe || items[i].id == "xcode-derived")
            items[i].selected = on
            selection[items[i].id] = on
        }
        objectWillChange.send()
    }

    func selectNone() {
        let currentIDs = Set(currentTabItems.map(\.id))
        for i in items.indices where currentIDs.contains(items[i].id) {
            items[i].selected = false
            selection[items[i].id] = false
        }
        objectWillChange.send()
    }

    func refreshDisk() {
        disk = CleanerEngine.diskInfo()
    }

    func startScan() {
        guard !isScanning else { return }
        isScanning = true
        scannedCount = 0
        var catalog = CleanerEngine.makeCatalog()
        for i in catalog.indices {
            if let old = selection[catalog[i].id] {
                catalog[i].selected = old && catalog[i].exists
            }
        }
        items = catalog
        for i in items.indices {
            selection[items[i].id] = items[i].selected
        }

        let snapshot = items
        Task.detached(priority: .userInitiated) {
            CleanerEngine.scanAll(items: snapshot) { updated in
                Task { @MainActor in
                    if let idx = self.items.firstIndex(where: { $0.id == updated.id }) {
                        var copy = updated
                        copy.selected = (self.selection[updated.id] ?? updated.selected)
                            && updated.exists
                            && updated.sizeBytes > 0
                        if updated.id == "downloads" { copy.selected = false }
                        self.items[idx] = copy
                        self.selection[copy.id] = copy.selected
                        self.scannedCount += 1
                    }
                }
            }
            await MainActor.run {
                self.isScanning = false
                self.refreshDisk()
            }
        }
    }

    func prepareClean() {
        let targets = currentTabItems.filter { isSelected($0.id) && $0.exists && $0.sizeBytes > 0 }
        guard !targets.isEmpty else { return }
        pendingCleanIDs = Set(targets.map(\.id))
        let size = targets.map(\.sizeBytes).reduce(0, +)
        let sizeText = ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
        let names = targets.prefix(8).map { localizedCatalog($0.name) }.joined(separator: "\n· ")
        let more = targets.count > 8 ? localizedFormat("confirm.more", targets.count) : ""
        confirmMessage = localizedFormat(
            "confirm.message",
            localizedTabTitle,
            sizeText,
            names,
            more
        )
        showConfirm = true
    }

    func performClean() {
        let cleanIDs = pendingCleanIDs
        guard !cleanIDs.isEmpty else { return }
        isCleaning = true
        var targets = items.filter { cleanIDs.contains($0.id) && $0.exists && $0.sizeBytes > 0 }
        for index in targets.indices {
            targets[index].selected = true
        }
        let cleanLanguage = language
        Task.detached(priority: .userInitiated) {
            let result = CleanerEngine.cleanSelected(targets, language: cleanLanguage)
            await MainActor.run {
                self.pendingCleanIDs.removeAll()
                self.isCleaning = false
                self.lastFreedText = ByteCountFormatter.string(fromByteCount: result.freedBytes, countStyle: .file)
                self.resultMessage = self.localizedFormat(
                    "clean.result",
                    result.successCount,
                    result.failCount,
                    ByteCountFormatter.string(fromByteCount: result.freedBytes, countStyle: .file),
                    result.messages.prefix(12).joined(separator: "\n")
                )
                self.showResult = true
                self.refreshDisk()
                self.startScan()
            }
        }
    }
}

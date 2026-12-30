import UIKit
import UniformTypeIdentifiers
import share_handler_ios_models

/// Copies what was shared into the App Group and leaves it there for the app
/// (WaitingShares in AppDelegate.swift).
@MainActor
final class SharedItemReader {
    /// Names this share: its file among those that wait for the app, the folder
    /// of its attachments, and the link that opens the app. The time comes
    /// first, so that the names sort by age.
    let id = String(format: "%013.0f-", Date().timeIntervalSince1970 * 1000) + UUID().uuidString

    private static let maxWaiting = 10
    private static let folderName = "SharedRecipes"
    /// One JSON file for each share the app has not taken yet.
    private static let waitingName = "WaitingShares"

    private(set) var attachments: [SharedAttachment] = []
    private(set) var texts: [String] = []
    private(set) var unreadable = 0

    private let appGroup: String
    private var folder: URL?
    private var usedNames = Set<String>()

    init(appGroup: String) {
        self.appGroup = appGroup
    }

    var isEmpty: Bool { attachments.isEmpty && texts.isEmpty }

    // MARK: Reading

    /// Reads one item after the other, so only one is in memory at a time.
    /// An item that cannot be read is counted and the others go on.
    func read(_ items: [NSExtensionItem]) async {
        removeOldCopies()
        for provider in items.flatMap({ $0.attachments ?? [] }) {
            if Task.isCancelled { return }
            do {
                try await read(provider)
            } catch {
                NSLog("[Share] an item could not be read: \(error)")
                unreadable += 1
            }
        }
        // Some apps put the text on the item itself.
        if isEmpty {
            for item in items { add(text: item.attributedContentText?.string) }
        }
    }

    private func read(_ provider: NSItemProvider) async throws {
        let types = provider.registeredTypeIdentifiers.compactMap { UTType($0) }
        let isFile = types.contains(.fileURL)

        if let type = Self.imageType(types) {
            return try await addImage(provider, type)
        }
        if let pdf = types.first(where: { $0.conforms(to: .pdf) }) {
            return try await addFile(provider, pdf)
        }
        if !isFile, let link = types.first(where: { $0.conforms(to: .url) }) {
            let value = try await provider.loadItem(forTypeIdentifier: link.identifier)
            if let url = Self.url(value) {
                if url.isFileURL { return try copy(url) }
                return add(text: url.absoluteString)
            }
            throw ShareError.unreadable
        }
        if !isFile, let text = types.first(where: { $0 == .text || $0.conforms(to: .plainText) }) {
            return try await addText(provider, text)
        }
        // A recipe file of another app has a type the system does not know.
        let type = types.first { !$0.conforms(to: .url) }
        try await addFile(provider, type)
    }

    /// The formats every part of the app can read come first: Photos offers a
    /// JPEG next to a HEIC.
    private static func imageType(_ types: [UTType]) -> UTType? {
        types.first { $0.conforms(to: .jpeg) }
            ?? types.first { $0.conforms(to: .png) }
            ?? types.first { $0.conforms(to: .image) }
    }

    private func addText(_ provider: NSItemProvider, _ type: UTType) async throws {
        let value = try await provider.loadItem(forTypeIdentifier: type.identifier)
        if let url = value as? URL, url.isFileURL { return try copy(url) }
        let text = (value as? String)
            ?? (value as? NSAttributedString)?.string
            ?? (value as? Data).flatMap { String(data: $0, encoding: .utf8) }
        guard let text, !text.isEmpty else { throw ShareError.unreadable }
        add(text: text)
    }

    private func add(text: String?) {
        guard let text = text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else { return }
        if !texts.contains(text) { texts.append(text) }
    }

    private func addImage(_ provider: NSItemProvider, _ type: UTType) async throws {
        do {
            return try await copyRepresentation(provider, type, as: .image)
        } catch {
            // A picture that is not a file comes as the UIImage itself.
            let value = try await provider.loadItem(forTypeIdentifier: type.identifier)
            if let url = value as? URL { return try copy(url, as: .image) }
            let data = (value as? Data) ?? (value as? UIImage)?.jpegData(compressionQuality: 0.9)
            guard let data, let image = UTType.image(CGImageSourceCreateWithData(data as CFData, nil)) else { throw ShareError.unreadable }
            let target = try newFile(named: provider.suggestedName, type: image)
            try data.write(to: target)
            attachments.append(attachment(target, .image))
        }
    }

    private func addFile(_ provider: NSItemProvider, _ type: UTType?) async throws {
        if let type {
            do {
                return try await copyRepresentation(provider, type, as: .file)
            } catch {
                guard provider.registeredTypeIdentifiers.contains(UTType.fileURL.identifier) else { throw error }
            }
        }
        let value = try await provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier)
        guard let url = Self.url(value), url.isFileURL else { throw ShareError.unreadable }
        try copy(url)
    }

    /// The system writes the item to a file that is gone once the handler
    /// returns, so it is copied in there and not held in memory.
    private func copyRepresentation(_ provider: NSItemProvider, _ type: UTType, as kind: SharedAttachmentType) async throws {
        var name = provider.suggestedName
        if provider.registeredTypeIdentifiers.contains(UTType.fileURL.identifier),
           let value = try? await provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier),
           let original = Self.url(value), original.isFileURL,
           // Not the name of the HEIC when its JPEG is taken.
           kind == .file {
            name = original.lastPathComponent
        }
        let staged = try sharedFolder().appendingPathComponent(".\(UUID().uuidString)")
        let loadedName = try await Self.loadFile(provider, type, to: staged)
        do {
            var format = type
            if kind == .image {
                // A UIImage in an archive also calls itself an image.
                guard let real = UTType.image(CGImageSourceCreateWithURL(staged as CFURL, nil)) else {
                    throw ShareError.unreadable
                }
                format = real
            }
            let target = try newFile(named: name ?? loadedName, type: format, extensionOf: kind == .image ? nil : loadedName)
            try FileManager.default.moveItem(at: staged, to: target)
            attachments.append(attachment(target, kind))
        } catch {
            try? FileManager.default.removeItem(at: staged)
            throw error
        }
    }

    private nonisolated static func loadFile(_ provider: NSItemProvider, _ type: UTType, to target: URL) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            provider.loadFileRepresentation(forTypeIdentifier: type.identifier) { url, error in
                do {
                    guard let url else { throw error ?? ShareError.unreadable }
                    try copyFile(url, target)
                    continuation.resume(returning: url.lastPathComponent)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    private func copy(_ url: URL, as kind: SharedAttachmentType = .file) throws {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        let target = try newFile(named: url.lastPathComponent, type: nil)
        try Self.copyFile(url, target)
        attachments.append(attachment(target, kind))
    }

    private nonisolated static func copyFile(_ source: URL, _ target: URL) throws {
        if (try source.resourceValues(forKeys: [.isDirectoryKey])).isDirectory == true { throw ShareError.unreadable }
        try FileManager.default.copyItem(at: source, to: target)
    }

    /// The app cuts "file://" off and takes the rest as the path, so nothing
    /// in it is escaped.
    private func attachment(_ file: URL, _ kind: SharedAttachmentType) -> SharedAttachment {
        SharedAttachment(path: "file://" + file.path, type: kind)
    }

    private static func url(_ value: NSSecureCoding) -> URL? {
        if let url = value as? URL { return url }
        if let data = value as? Data { return URL(dataRepresentation: data, relativeTo: nil) }
        return (value as? String).flatMap { URL(string: $0) }
    }

    // MARK: The App Group

    private func groupFolder(_ name: String) throws -> URL {
        guard let group = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup) else {
            throw ShareError.noAppGroup
        }
        return group.appendingPathComponent(name, isDirectory: true)
    }

    /// This share's own folder, so it never touches the files of the last one.
    private func sharedFolder() throws -> URL {
        if let folder { return folder }
        let made = try groupFolder(Self.folderName).appendingPathComponent(id, isDirectory: true)
        try FileManager.default.createDirectory(at: made, withIntermediateDirectories: true)
        folder = made
        return made
    }

    private func newFile(named name: String?, type: UTType?, extensionOf loaded: String? = nil) throws -> URL {
        let clean = (name ?? "").replacingOccurrences(of: "/", with: "-").trimmingCharacters(in: .whitespacesAndNewlines)
        var stem = (clean as NSString).deletingPathExtension
        var ext = (clean as NSString).pathExtension
        // "Grandma's no. 1 cake" has no extension.
        if ext.range(of: "^(?=.*[A-Za-z])[A-Za-z0-9]{1,16}$", options: .regularExpression) == nil {
            stem = clean
            ext = ""
        }
        let known = [(loaded as NSString?)?.pathExtension, type?.preferredFilenameExtension]
            .compactMap { $0 }.first { !$0.isEmpty }
        // "IMG_1.HEIC" of which the JPEG was taken; "IMG_1.jpg" stays.
        let wrong = type?.conforms(to: .image) == true && UTType(filenameExtension: ext) != type
        if let known, ext.isEmpty || wrong { ext = known }
        stem = String(stem.prefix(80))
        if stem.isEmpty || stem.hasPrefix(".") { stem = "shared" }
        var candidate = stem
        var number = 2
        while !usedNames.insert("\(candidate).\(ext)".lowercased()).inserted {
            candidate = "\(stem) \(number)"
            number += 1
        }
        return try sharedFolder().appendingPathComponent(ext.isEmpty ? candidate : "\(candidate).\(ext)")
    }

    /// The shares that wait, oldest first.
    private func waiting() throws -> [URL] {
        try FileManager.default.contentsOfDirectory(at: groupFolder(Self.waitingName), includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
    }

    /// The app moves the files out as it takes them. What nobody waits for any
    /// more is removed here; a share of the last minutes may still be on its
    /// way.
    private func removeOldCopies() {
        let wanted = Set(((try? waiting()) ?? []).map { $0.deletingPathExtension().lastPathComponent })
        guard let folders = try? FileManager.default.contentsOfDirectory(
            at: groupFolder(Self.folderName), includingPropertiesForKeys: [.contentModificationDateKey]) else { return }
        for old in folders where !wanted.contains(old.lastPathComponent) {
            let changed = (try? old.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate
            if let changed, changed.timeIntervalSinceNow > -600 { continue }
            try? FileManager.default.removeItem(at: old)
        }
    }

    /// Takes back what was copied when the share is given up.
    func discard() {
        if let folder { try? FileManager.default.removeItem(at: folder) }
        folder = nil
    }

    /// Leaves the share where the app finds it, whether iOS opens the app now or
    /// the person does later. False when it could not be written.
    func store() -> Bool {
        let share = SharedMedia(
            attachments: attachments, conversationIdentifier: nil, content: texts.joined(separator: "\n"),
            speakableGroupName: nil, serviceName: nil, senderIdentifier: nil, imageFilePath: nil).toJson()
        do {
            let folder = try groupFolder(Self.waitingName)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try share.write(to: folder.appendingPathComponent("\(id).json"), options: .atomic)
            for old in try waiting().dropLast(Self.maxWaiting) { try? FileManager.default.removeItem(at: old) }
            return true
        } catch {
            NSLog("[Share] the share could not be stored: \(error)")
            return false
        }
    }
}

enum ShareError: Error {
    case unreadable
    case noAppGroup
}

private extension UTType {
    /// The format an image really has, from its first bytes.
    static func image(_ source: CGImageSource?) -> UTType? {
        source.flatMap(CGImageSourceGetType).flatMap { UTType($0 as String) }
    }
}

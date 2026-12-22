import UIKit

/// Takes what another app shares, copies it into the App Group and opens
/// Recipe Spellbook, which shows the import screen. The request is completed
/// only after that: the system may end the extension as soon as it is, and
/// copies that are still running would be lost.
@objc(ShareViewController)
final class ShareViewController: UIViewController {
    private let card = UIView()
    private let stack = UIStackView()
    private let spinner = UIActivityIndicatorView(style: .medium)
    private let label = UILabel()
    private let button = UIButton(type: .system)

    private lazy var hostBundleId: String = {
        // com.affluentlabs.recipespellbook.ShareExtension -> the app's own id.
        (Bundle.main.bundleIdentifier ?? "").components(separatedBy: ".").dropLast().joined(separator: ".")
    }()
    private lazy var reader = SharedItemReader(appGroup: "group.\(hostBundleId)")
    private var work: Task<Void, Never>?
    private var onButton: (() -> Void)?
    private var finished = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        buildCard()
        show(text("share.reading"), button: text("share.cancel"), busy: true) { [weak self] in self?.cancel() }
    }

    /// Not earlier: the app cannot be opened while the sheet is still coming up.
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard work == nil else { return }
        let items = (extensionContext?.inputItems ?? []).compactMap { $0 as? NSExtensionItem }
        work = Task { [weak self] in
            guard let self else { return }
            await self.reader.read(items)
            if !Task.isCancelled { self.didRead() }
        }
    }

    private func didRead() {
        if reader.isEmpty {
            show(text("share.nothing"), button: text("share.close"), busy: false) { [weak self] in self?.cancel() }
        } else if reader.unreadable > 0 {
            show(text("share.some"), button: text("share.continue"), busy: false) { [weak self] in self?.handOver() }
        } else {
            handOver()
        }
    }

    private func handOver() {
        show(text("share.opening"), button: nil, busy: true, action: nil)
        guard reader.store(),
              let link = URL(string: "ShareMedia-\(hostBundleId)://\(hostBundleId)?key=\(SharedItemReader.payloadKey)"),
              open(link, then: { [weak self] opened in
                  DispatchQueue.main.async { opened ? self?.complete() : self?.couldNotOpen() }
              }) else { return couldNotOpen() }
    }

    /// A share extension has no other way to open its app than the
    /// application object at the end of the responder chain, and Swift hides
    /// its open method from extensions. False when there is no such object.
    private func open(_ link: URL, then done: @escaping (Bool) -> Void) -> Bool {
        typealias Done = @convention(block) (Bool) -> Void
        typealias Open = @convention(c) (AnyObject, Selector, NSURL, NSDictionary, Done?) -> Void
        let selector = NSSelectorFromString("openURL:options:completionHandler:")
        var responder: UIResponder? = self
        while let current = responder {
            if let application = current as? UIApplication, application.responds(to: selector) {
                let open = unsafeBitCast(application.method(for: selector), to: Open.self)
                open(application, selector, link as NSURL, [:], done)
                return true
            }
            responder = current.next
        }
        return false
    }

    private func couldNotOpen() {
        show(text("share.notOpened"), button: text("share.close"), busy: false) { [weak self] in self?.cancel() }
    }

    private func complete() {
        guard !finished else { return }
        finished = true
        extensionContext?.completeRequest(returningItems: [], completionHandler: nil)
    }

    private func cancel() {
        guard !finished else { return }
        finished = true
        work?.cancel()
        reader.discard()
        extensionContext?.cancelRequest(withError: CocoaError(.userCancelled))
    }

    // MARK: Card

    private func text(_ key: String) -> String { NSLocalizedString(key, comment: "") }

    private func show(_ message: String, button title: String?, busy: Bool, action: (() -> Void)?) {
        label.text = message
        busy ? spinner.startAnimating() : spinner.stopAnimating()
        spinner.isHidden = !busy
        button.setTitle(title, for: .normal)
        button.isHidden = title == nil
        onButton = action
        UIAccessibility.post(notification: .screenChanged, argument: label)
    }

    private func buildCard() {
        card.backgroundColor = .secondarySystemBackground
        card.layer.cornerRadius = 20
        card.layer.cornerCurve = .continuous
        card.layer.shadowOpacity = 0.15
        card.layer.shadowRadius = 24
        card.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(card)

        label.font = .preferredFont(forTextStyle: .body)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .label
        label.textAlignment = .center
        label.numberOfLines = 0

        button.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        button.titleLabel?.adjustsFontForContentSizeCategory = true
        // The app's terracotta.
        button.tintColor = UIColor { $0.userInterfaceStyle == .dark ? Self.accentDark : Self.accentLight }
        button.addAction(UIAction { [weak self] _ in self?.onButton?() }, for: .touchUpInside)
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true

        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 14
        [spinner, label, button].forEach(stack.addArrangedSubview)
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)

        let width = card.widthAnchor.constraint(equalToConstant: 300)
        width.priority = .defaultHigh
        NSLayoutConstraint.activate([
            card.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            card.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            card.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 24),
            width,
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 24),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
        ])
    }

    private static let accentLight = UIColor(red: 0xB8 / 255, green: 0x5C / 255, blue: 0x38 / 255, alpha: 1)
    private static let accentDark = UIColor(red: 0xEE / 255, green: 0x9A / 255, blue: 0x6E / 255, alpha: 1)
}

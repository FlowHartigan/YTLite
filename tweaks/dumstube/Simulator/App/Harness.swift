import SwiftUI
import UIKit

@objc(YTHeaderView)
final class FixtureYTHeaderView: UIView {}

@main
struct WordmarkHarnessApp: App {
    var body: some Scene { WindowGroup { FixtureHost().ignoresSafeArea(edges: .bottom) } }
}

struct FixtureHost: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> FixtureController { FixtureController() }
    func updateUIViewController(_ controller: FixtureController, context: Context) {}
}

final class FixtureController: UIViewController {
    private var header: FixtureYTHeaderView?
    private var logo: UIImageView?
    private var cycle = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        let recreate = UIButton(type: .system)
        recreate.setTitle("Recreate header", for: .normal)
        recreate.accessibilityIdentifier = "recreate"
        recreate.addTarget(self, action: #selector(rebuild), for: .touchUpInside)
        let reload = UIButton(type: .system)
        reload.setTitle("Host replaces logo", for: .normal)
        reload.accessibilityIdentifier = "reload-logo"
        reload.addTarget(self, action: #selector(restoreOriginal), for: .touchUpInside)
        let actions = UIStackView(arrangedSubviews: [recreate, reload])
        actions.axis = .vertical
        actions.spacing = 16
        actions.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(actions)
        NSLayoutConstraint.activate([
            actions.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            actions.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
        rebuild()
    }

    @objc private func rebuild() {
        header?.removeFromSuperview()
        let current = FixtureYTHeaderView()
        current.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(current)
        NSLayoutConstraint.activate([
            current.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            current.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            current.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            current.heightAnchor.constraint(equalToConstant: 70),
        ])
        let logo = UIImageView(frame: CGRect(x: 18, y: 12, width: 96, height: 24))
        logo.isAccessibilityElement = true
        logo.accessibilityIdentifier = "fixture-logo"
        let other = UIImageView(frame: CGRect(x: 244, y: 12, width: 96, height: 24))
        other.image = synthetic()
        other.accessibilityLabel = "Unrelated image"
        other.accessibilityIdentifier = "unrelated"
        other.isAccessibilityElement = true
        current.addSubview(logo)
        current.addSubview(other)
        self.header = current
        self.logo = logo
        // Model the async logo assignment seen on the real Home screen.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self, weak logo] in
            guard let self, let logo, logo === self.logo else { return }
            logo.image = UIImage(named: "youtube_logo")
        }
    }

    @objc private func restoreOriginal() {
        // Once recognized, even a new unnamed/freshly rendered image can arrive.
        logo?.accessibilityLabel = "Native replacement"
        logo?.image = synthetic()
        cycle += 1
        view.accessibilityValue = String(cycle)
    }

    private func synthetic() -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 96, height: 24)).image { ctx in
            UIColor.blue.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 96, height: 24))
        }
    }
}

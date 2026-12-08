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
        let inspect = UIButton(type: .system)
        inspect.setTitle("Check rendered badge", for: .normal)
        inspect.accessibilityIdentifier = "inspect"
        inspect.addTarget(self, action: #selector(checkRenderedBadge(_:)), for: .touchUpInside)
        let actions = UIStackView(arrangedSubviews: [recreate, reload, inspect])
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

    @objc private func checkRenderedBadge(_ sender: UIButton) {
        // Sample inside the red badge (away from the white triangle).
        guard let image = logo?.image?.cgImage,
              let point = image.cropping(to: CGRect(
                  x: CGFloat(image.width / 16), y: CGFloat(image.height / 2), width: 1, height: 1
              )) else {
            sender.accessibilityValue = "missing image"
            return
        }
        var pixel = [UInt8](repeating: 0, count: 4)
        pixel.withUnsafeMutableBytes { (bytes: UnsafeMutableRawBufferPointer) in
            let context = CGContext(data: bytes.baseAddress, width: 1, height: 1,
                                    bitsPerComponent: 8, bytesPerRow: 4,
                                    space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            context?.draw(point, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        }
        sender.accessibilityValue = pixel[0] > 170 && pixel[1] < 125 && pixel[2] < 140
            ? "red badge" : "native image"
    }

    private func synthetic() -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 96, height: 24)).image { ctx in
            UIColor.blue.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 96, height: 24))
        }
    }
}

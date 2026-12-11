import Flutter
import UIKit

/// Registers the floating frost tab bar platform view.
enum NativeFrostTabBarPlugin {
  static let viewType = "harbor/native_frost_tab_bar"

  static func register(with registry: FlutterPluginRegistry) {
    guard let registrar = registry.registrar(forPlugin: "NativeFrostTabBarPlugin")
    else { return }
    let factory = NativeFrostTabBarFactory(messenger: registrar.messenger())
    registrar.register(factory, withId: viewType)
  }
}

private final class NativeFrostTabBarFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> (FlutterMessageCodec & NSObjectProtocol) {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    NativeFrostTabBarPlatformView(
      frame: frame,
      viewId: viewId,
      arguments: args as? [String: Any],
      messenger: messenger
    )
  }
}

/// Stock system UITabBar — do not restyle backgrounds/corners/shadows.
/// On iOS 26+, UIKit draws the Apple Music–style Liquid Glass floating bar.
private final class NativeFrostTabBarPlatformView: NSObject, FlutterPlatformView, UITabBarDelegate {
  private let container = UIView()
  private let tabBar = UITabBar()
  private let channel: FlutterMethodChannel
  private var items: [UITabBarItem] = []
  private var selectedIndex = 0
  private var accent = UIColor(red: 0.15, green: 0.36, blue: 0.59, alpha: 1)

  init(
    frame: CGRect,
    viewId: Int64,
    arguments: [String: Any]?,
    messenger: FlutterBinaryMessenger
  ) {
    channel = FlutterMethodChannel(
      name: "harbor/native_frost_tab_bar/\(viewId)",
      binaryMessenger: messenger
    )
    super.init()

    container.frame = frame
    container.backgroundColor = .clear
    container.isOpaque = false

    selectedIndex = arguments?["selectedIndex"] as? Int ?? 0
    if let argb = arguments?["accent"] as? Int {
      accent = UIColor(argb: argb)
    }
    if let isDark = arguments?["isDark"] as? Bool {
      container.overrideUserInterfaceStyle = isDark ? .dark : .light
    }

    // IMPORTANT: no UITabBarAppearance / cornerRadius / backgroundImage / shadow.
    // Those overrides kill iOS 26 Liquid Glass (WWDC25).
    tabBar.translatesAutoresizingMaskIntoConstraints = false
    tabBar.delegate = self
    tabBar.tintColor = accent
    tabBar.isTranslucent = true
    container.addSubview(tabBar)

    NSLayoutConstraint.activate([
      tabBar.leadingAnchor.constraint(equalTo: container.leadingAnchor),
      tabBar.trailingAnchor.constraint(equalTo: container.trailingAnchor),
      tabBar.bottomAnchor.constraint(equalTo: container.bottomAnchor),
    ])

    let labels = arguments?["labels"] as? [String] ?? []
    let symbols = arguments?["symbols"] as? [String] ?? []
    rebuildItems(labels: labels, symbols: symbols)

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else {
        result(FlutterMethodNotImplemented)
        return
      }
      switch call.method {
      case "setSelectedIndex":
        if let index = call.arguments as? Int {
          self.select(index: index, notify: false)
          result(nil)
        } else {
          result(FlutterError(code: "bad_args", message: "Expected int", details: nil))
        }
      case "setAppearance":
        if let args = call.arguments as? [String: Any] {
          if let argb = args["accent"] as? Int {
            self.accent = UIColor(argb: argb)
            self.tabBar.tintColor = self.accent
          }
          if let isDark = args["isDark"] as? Bool {
            self.container.overrideUserInterfaceStyle = isDark ? .dark : .light
          }
          result(nil)
        } else {
          result(FlutterError(code: "bad_args", message: "Expected map", details: nil))
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func view() -> UIView { container }

  private func rebuildItems(labels: [String], symbols: [String]) {
    let count = max(labels.count, symbols.count)
    var built: [UITabBarItem] = []
    for index in 0..<count {
      let title = index < labels.count ? labels[index] : "Tab \(index + 1)"
      let symbol = index < symbols.count ? symbols[index] : "circle"
      let image = UIImage(systemName: symbol)
      // Prefer filled variant when available (house.fill, gearshape.fill, …).
      let filledName = symbol.hasSuffix(".fill") ? symbol : "\(symbol).fill"
      let selected = UIImage(systemName: filledName) ?? image
      let item = UITabBarItem(title: title, image: image, selectedImage: selected)
      item.tag = index
      built.append(item)
    }
    items = built
    tabBar.items = items
    if selectedIndex >= 0, selectedIndex < items.count {
      tabBar.selectedItem = items[selectedIndex]
    }
  }

  private func select(index: Int, notify: Bool) {
    guard index >= 0, index < items.count else { return }
    let changed = selectedIndex != index
    selectedIndex = index
    tabBar.selectedItem = items[index]
    if notify && changed {
      UISelectionFeedbackGenerator().selectionChanged()
      channel.invokeMethod("onSelected", arguments: selectedIndex)
    }
  }

  func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
    select(index: item.tag, notify: true)
  }
}

private extension UIColor {
  convenience init(argb: Int) {
    let value = UInt32(bitPattern: Int32(truncatingIfNeeded: argb))
    let a = CGFloat((value >> 24) & 0xFF) / 255
    let r = CGFloat((value >> 16) & 0xFF) / 255
    let g = CGFloat((value >> 8) & 0xFF) / 255
    let b = CGFloat(value & 0xFF) / 255
    self.init(red: r, green: g, blue: b, alpha: a)
  }
}

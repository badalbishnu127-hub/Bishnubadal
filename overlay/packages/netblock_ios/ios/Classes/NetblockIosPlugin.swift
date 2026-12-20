import Flutter
import NetworkExtension
import UIKit

/// iPhone ma NetBlock ko engine sanga Flutter le kura garne bato.
/// Rules haru App Group ko UserDefaults ma rakhchha, tunnel (VPN) le tyahi bata padhchha.
public class NetblockIosPlugin: NSObject, FlutterPlugin {
    static let appGroup = "group.com.netblock.netblock"
    static let tunnelBundleId = "com.netblock.netblock.tunnel"

    private var defaults: UserDefaults? { UserDefaults(suiteName: Self.appGroup) }

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "netblock/engine", binaryMessenger: registrar.messenger())
        registrar.addMethodCallDelegate(NetblockIosPlugin(), channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let args = call.arguments as? [String: Any] ?? [:]
        switch call.method {
        case "getRules":
            loadManager { manager in
                let d = self.defaults
                var enabled = false
                if let m = manager {
                    let s = m.connection.status
                    enabled = m.isOnDemandEnabled || s == .connected || s == .connecting || s == .reasserting
                }
                result([
                    "wifiIds": d?.stringArray(forKey: "wifiIds") ?? [],
                    "dataIds": d?.stringArray(forKey: "dataIds") ?? [],
                    "custom": d?.stringArray(forKey: "custom") ?? [],
                    "enabled": enabled,
                ])
            }

        case "setRules":
            let d = defaults
            for key in ["wifiIds", "dataIds", "custom", "wifiDomains", "dataDomains"] {
                d?.set(args[key] as? [String] ?? [], forKey: key)
            }
            d?.synchronize()
            reloadTunnel()
            result(true)

        case "start":
            startTunnel(result)

        case "stop":
            stopTunnel(result)

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    // MARK: - VPN configuration

    private func loadManager(_ done: @escaping (NETunnelProviderManager?) -> Void) {
        NETunnelProviderManager.loadAllFromPreferences { managers, _ in
            let m = managers?.first {
                ($0.protocolConfiguration as? NETunnelProviderProtocol)?.providerBundleIdentifier == Self.tunnelBundleId
            }
            DispatchQueue.main.async { done(m) }
        }
    }

    private func startTunnel(_ result: @escaping FlutterResult) {
        loadManager { existing in
            let manager = existing ?? NETunnelProviderManager()
            let proto = NETunnelProviderProtocol()
            proto.providerBundleIdentifier = Self.tunnelBundleId
            proto.serverAddress = "NetBlock (yo phone bhitra)"
            manager.protocolConfiguration = proto
            manager.localizedDescription = "NetBlock"
            manager.isEnabled = true
            // Phone restart bhaye pani aafai feri chalos
            manager.onDemandRules = [NEOnDemandRuleConnect()]
            manager.isOnDemandEnabled = true

            // Pahilo choti iPhone le "Add VPN Configuration?" sodhchha
            manager.saveToPreferences { error in
                if error != nil {
                    DispatchQueue.main.async { result(false) }
                    return
                }
                manager.loadFromPreferences { _ in
                    do {
                        try manager.connection.startVPNTunnel()
                        DispatchQueue.main.async { result(true) }
                    } catch {
                        DispatchQueue.main.async { result(false) }
                    }
                }
            }
        }
    }

    private func stopTunnel(_ result: @escaping FlutterResult) {
        loadManager { manager in
            guard let m = manager else { result(true); return }
            m.isOnDemandEnabled = false
            m.saveToPreferences { _ in
                m.connection.stopVPNTunnel()
                DispatchQueue.main.async { result(true) }
            }
        }
    }

    /// Rule badliyo bhane chalirakheko tunnel lai feri padhna bhanne
    private func reloadTunnel() {
        loadManager { manager in
            guard let session = manager?.connection as? NETunnelProviderSession,
                  session.status == .connected else { return }
            try? session.sendProviderMessage("reload".data(using: .utf8)!) { _ in }
        }
    }
}

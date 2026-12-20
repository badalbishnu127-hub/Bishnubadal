import Network
import NetworkExtension

/// iPhone ko block engine.
///
/// iPhone le arko app ko traffic chhutyauna didaina, tyasaile NetBlock le
/// "domain" (server ko naam) anusar block garchha. Block gareko domain
/// (jastai facebook.com) ko DNS sodhai matra yo tunnel ma aauchha, ra hami
/// "yo naam chhaina" (NXDOMAIN) bhanera jawaf dinchhau. Tyasaile tyo app
/// server samma pugna sakdaina. Aru sabai internet tunnel bahira normal chalchha.
class PacketTunnelProvider: NEPacketTunnelProvider {
    private let appGroup = "group.com.netblock.netblock"
    private let tunnelIP = "10.111.222.1"
    private let dnsIP = "10.111.222.2"

    private var wifiMonitor: NWPathMonitor?
    private var onWifi = true
    private let queue = DispatchQueue(label: "netblock.tunnel")

    override func startTunnel(options: [String: NSObject]?, completionHandler: @escaping (Error?) -> Void) {
        let monitor = NWPathMonitor(requiredInterfaceType: .wifi)
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self = self else { return }
            let wifi = path.status == .satisfied
            if wifi != self.onWifi {
                self.onWifi = wifi
                self.applySettings(nil)
            }
        }
        monitor.start(queue: queue)
        wifiMonitor = monitor
        onWifi = monitor.currentPath.status == .satisfied

        applySettings { [weak self] error in
            completionHandler(error)
            if error == nil { self?.readPackets() }
        }
    }

    override func stopTunnel(with reason: NEProviderStopReason, completionHandler: @escaping () -> Void) {
        wifiMonitor?.cancel()
        wifiMonitor = nil
        completionHandler()
    }

    override func handleAppMessage(_ messageData: Data, completionHandler: ((Data?) -> Void)?) {
        applySettings { _ in completionHandler?(nil) }
    }

    // MARK: - Settings

    private func blockedDomains() -> [String] {
        let d = UserDefaults(suiteName: appGroup)
        let list = d?.stringArray(forKey: onWifi ? "wifiDomains" : "dataDomains") ?? []
        return Array(Set(list.map { $0.lowercased() }.filter { !$0.isEmpty }))
    }

    private func applySettings(_ done: ((Error?) -> Void)?) {
        let settings = NEPacketTunnelNetworkSettings(tunnelRemoteAddress: "127.0.0.1")

        let ipv4 = NEIPv4Settings(addresses: [tunnelIP], subnetMasks: ["255.255.255.255"])
        // Tunnel ma hamro nakkali DNS server matra, aru traffic bahira normal
        ipv4.includedRoutes = [NEIPv4Route(destinationAddress: dnsIP, subnetMask: "255.255.255.255")]
        settings.ipv4Settings = ipv4

        let domains = blockedDomains()
        let dns = NEDNSSettings(servers: [dnsIP])
        // Khali list le "sabai domain" bujhauchha, tyasaile kehi block nabhaye nakkali naam
        dns.matchDomains = domains.isEmpty ? ["netblock.invalid"] : domains
        dns.matchDomainsNoSearch = true
        settings.dnsSettings = dns

        setTunnelNetworkSettings(settings) { error in done?(error) }
    }

    // MARK: - Packets

    private func readPackets() {
        packetFlow.readPackets { [weak self] packets, _ in
            guard let self = self else { return }
            var replies: [Data] = []
            for p in packets {
                if let r = PacketTunnelProvider.nxdomainReply(to: p) { replies.append(r) }
            }
            if !replies.isEmpty {
                let protos = replies.map { _ in NSNumber(value: AF_INET) }
                self.packetFlow.writePackets(replies, withProtocols: protos)
            }
            self.readPackets()
        }
    }

    /// IPv4 + UDP + DNS query aayo bhane "NXDOMAIN" jawaf banaune.
    static func nxdomainReply(to packet: Data) -> Data? {
        let b = [UInt8](packet)
        guard b.count >= 20, b[0] >> 4 == 4, b[9] == 17 else { return nil }
        let ihl = Int(b[0] & 0x0f) * 4
        guard b.count >= ihl + 8 + 12 else { return nil }
        let dstPort = Int(b[ihl + 2]) << 8 | Int(b[ihl + 3])
        guard dstPort == 53 else { return nil }

        let dnsStart = ihl + 8
        // Question section ko lambai pattaa lagaune
        var i = dnsStart + 12
        while i < b.count {
            let len = Int(b[i])
            if len == 0 { i += 1; break }
            if len & 0xC0 != 0 { i += 2; break }
            i += 1 + len
        }
        i += 4 // QTYPE + QCLASS
        guard i <= b.count else { return nil }

        var dns = Array(b[dnsStart..<i])
        dns[2] = 0x80 | (dns[2] & 0x79)          // QR=1, opcode ra RD rakhne
        dns[3] = 0x80 | 0x03                     // RA=1, RCODE=NXDOMAIN
        dns[4] = 0; dns[5] = 1                    // QDCOUNT=1
        for k in 6..<12 { dns[k] = 0 }            // AN/NS/AR = 0

        // IP header: source/destination saatne
        var ip = Array(b[0..<ihl])
        let src = Array(ip[12..<16])
        ip[12..<16] = ip[16..<20]
        ip[16..<20] = src[0..<4]
        let total = ihl + 8 + dns.count
        ip[2] = UInt8(total >> 8); ip[3] = UInt8(total & 0xff)
        ip[6] = 0; ip[7] = 0                      // fragment flag hataune
        ip[8] = 64                                // TTL
        ip[10] = 0; ip[11] = 0
        var sum: UInt32 = 0
        var j = 0
        while j < ihl {
            sum += UInt32(ip[j]) << 8 | UInt32(ip[j + 1])
            j += 2
        }
        while sum >> 16 != 0 { sum = (sum & 0xffff) + (sum >> 16) }
        let csum = ~UInt16(sum & 0xffff)
        ip[10] = UInt8(csum >> 8); ip[11] = UInt8(csum & 0xff)

        // UDP header: port saatne, checksum 0 (IPv4 ma chalchha)
        let udpLen = 8 + dns.count
        let udp: [UInt8] = [
            b[ihl + 2], b[ihl + 3], b[ihl], b[ihl + 1],
            UInt8(udpLen >> 8), UInt8(udpLen & 0xff), 0, 0,
        ]
        return Data(ip + udp + dns)
    }
}

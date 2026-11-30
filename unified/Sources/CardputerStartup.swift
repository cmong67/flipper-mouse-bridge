// The only retried command is the side-effect-free initial PING.
struct CardputerStartup {
    private(set) var attempts = 0
    mutating func reset() { attempts = 0 }
    mutating func sentPing() { attempts += 1 }
    var active: Bool { attempts > 0 }
    var pingTimeout: Double { attempts < 3 ? 0.75 : 1.5 }
    var mayRetryPing: Bool { attempts > 0 && attempts < 3 }

    static func safeStatus(_ reply: String) -> Bool {
        let fields = Set(reply.split(separator: " "))
        return fields.contains("HID=1") && fields.contains("ARMED=0") &&
            fields.contains("BUTTONS=0") && !fields.contains("ARMED=1")
    }
}

// The Cardputer's USB telemetry channel stays up without permitting HID commands.
enum CardputerControlMode {
    case control, waitingForStop, waitingForStatus, dashboard
    func allows(_ command: String) -> Bool {
        if self == .control { return true }
        let verb = command.split(separator: " ").first
        if verb == "stop" { return true }
        if self == .waitingForStop { return false }
        if verb == "status" { return true }
        if self == .waitingForStatus { return false }
        return verb == "host" || verb == "observe" || verb == "viewport"
    }
    mutating func acknowledgeStop(_ line: String) -> Bool {
        guard self == .waitingForStop, line == "OK STOP" else { return false }
        self = .waitingForStatus
        return true
    }
    mutating func confirmStatus(_ line: String) -> Bool {
        guard self == .waitingForStatus || self == .dashboard,
              line.hasPrefix("OK HID="), CardputerStartup.safeStatus(line) else { return false }
        self = .dashboard
        return true
    }
}

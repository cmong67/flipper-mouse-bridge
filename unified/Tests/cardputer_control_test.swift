@main struct CardputerControlTest {
    static func main() {
        var mode = CardputerControlMode.waitingForStop
        let writes = ["arm", "click left", "down left", "up left", "drag 0 30", "swipe 0 -100", "move 20 30", "scroll 0 1", "double left", "quit"]
        let display = ["host -80 10 2 Finder", "observe event 1 2 1 0 0 0 0 0", "viewport 2560 1440"]
        let safe = "OK HID=1 ARMED=0 BUTTONS=0"
        precondition(!mode.confirmStatus(safe))
        precondition(!mode.acknowledgeStop("ERR failed"))
        precondition(!mode.allows("status") && mode.allows("stop"))
        precondition(display.allSatisfy { !mode.allows($0) })
        precondition(mode.acknowledgeStop("OK STOP"))
        precondition(mode.allows("status") && !mode.allows(display[0]))
        precondition(!mode.confirmStatus("OK HID=1 ARMED=1 BUTTONS=0"))
        precondition(!mode.confirmStatus("OK HID=1 ARMED=0 BUTTONS=1"))
        precondition(mode.confirmStatus(safe))
        precondition(writes.allSatisfy { !mode.allows($0) })
        precondition(display.allSatisfy { mode.allows($0) })
        precondition(!mode.confirmStatus("OK HID=0 ARMED=0 BUTTONS=0"))
        print("PASS: STOP and verified disarm before dashboard frames; telemetry allowed; HID verbs rejected")
    }
}

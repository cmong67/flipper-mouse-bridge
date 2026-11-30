@main struct CardputerStartupTest {
    static func main() {
        var state = CardputerStartup()
        precondition(!state.active && !state.mayRetryPing)
        state.sentPing(); precondition(state.mayRetryPing && state.pingTimeout == 0.75)
        state.sentPing(); precondition(state.mayRetryPing && state.attempts == 2)
        state.sentPing(); precondition(!state.mayRetryPing && state.pingTimeout == 1.5)
        state.reset(); precondition(!state.active && state.attempts == 0)
        precondition(CardputerStartup.safeStatus("OK HID=1 ARMED=0 BUTTONS=0"))
        for bad in ["OK HID=0 ARMED=0 BUTTONS=0", "OK HID=1 ARMED=1 BUTTONS=0",
                    "OK HID=1 ARMED=0 BUTTONS=1", "OK HID=1 BUTTONS=0", "ERR disarmed"] {
            precondition(!CardputerStartup.safeStatus(bad))
        }
        print("Cardputer startup retry and disarm gates passed")
    }
}

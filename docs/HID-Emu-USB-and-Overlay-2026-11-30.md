# HID Emu: USB startup and target overlay

## Source changes
- Keep the custom target ring hidden while disconnected or not ready. The normal system pointer remains unchanged. The ring returns when the bridge is ready and Overlay is enabled.
- The USB startup handshake retries only the initial ping, on the same port, with a bounded timeout. Require STOP and a ready, disarmed status with no held buttons before showing Connected. Never replay input or reconnect automatically.
- Require exclusive serial access; preserve the existing packaged release.

## Validation scope
- Similar changes were live-tested in separate local builds: USB unplug/replug followed by manual reconnect confirmed disarmed operation and the device display; a separate manual Disconnect test confirmed the custom overlay went from one visible panel to zero with Overlay still enabled.
- This branch is a scoped source backport, not those local binaries. It carries the connection and overlay tests only, not experimental application integrations or capture materials.
- An independent, unpublished firmware candidate simulated 80 full-frame redraws versus 159 over 20 seconds of equivalent idle traffic. That is a simulation result, not a hardware benchmark. Firmware was not flashed or live-qualified.

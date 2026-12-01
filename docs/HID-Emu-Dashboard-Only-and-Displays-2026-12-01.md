# Dashboard only and device displays

- With **Device screen** enabled, **Disconnect** now turns off pointer commands without ending the device display feed. The host awaits an acknowledged STOP and ready, disarmed status with zero held buttons. After that it permits only status and display telemetry; the target overlay is hidden.
- **Connect controls** returns to control mode disarmed. Use the separate USB or Bluetooth disconnect button to close the link and stop telemetry.
- The Cardputer's aspect-fitted movement plot is 84 × 47 at 16:9 (previously 32 × 18), alongside the existing coordinate sizing and mouse-button indicators.
- Flipper’s expanded monochrome layout emphasizes coordinates, live status and SAFE/ARMED, with distinct L/R/M indicators. Its backlight wakes on pointer motion, clicks and scrolling without treating repeated coordinates or status messages as input.
- The device behavior was verified on separate local builds (Mac 2.4.3 and 2.4.4, Cardputer 1.4.3, Flipper companion 1.3.2): running firmware, STOP, disarmed dashboard, and acknowledgements for coordinates and observed mouse state. Backlight triggers were covered in a host test; actual LCD light level was not measured.
- This is a scoped source backport, not a release of the local binaries. Existing packaged downloads and release catalog are unchanged.

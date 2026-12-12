# Scroll verification and local processing: engineering note

This is a development note, not a release announcement. The supported hardware bridge remains the baseline. No installation, firmware upgrade, or permission change is needed to read or use the test design.

## What the macOS-only experiment established

The goal was to learn whether an app could scroll a game chat without the USB HID bridge. In a macOS test of Kingshot, standard scripted wheel and drag attempts did not produce a verified row change in the tested view. The game did scroll with a physical mouse in a separate observation. The evidence was not a controlled comparison across builds or machines.

In a separate temporary software-controller experiment, the targeted test stopped at its input-safety preflight. The foreground/window and button-state checks did not satisfy the test guard, so that attempt **did not dispatch input**. A neutral-window capture was also canceled; it did not qualify the game path. The software-only prototype was retired. These observations do **not** establish that macOS blocks synthetic scrolling generally, that Kingshot rejected a posted event, or that broader permissions would solve the problem. Avoid weakening system security settings to chase an ambiguous result.

## The next design

1. **Calibrate the window and the view separately.** Store relative bounds for the scroll pane and a safe drag path. Revalidate which view is active and watch for layout changes or overlays. A popup, delayed loading, invalid input, and end of history are different cases even if all look like an unchanged screen.
2. **Measure motion while the action is happening.** In an opt-in selected-window monitor, inspect row-wise pixel signatures in three lanes of the chat pane. Require agreement on vertical displacement. A small localized change is not sufficient. Low-texture, repeating, or inconsistent results may remain uncertain. The monitor does not send input or save video.
3. **Separate motion from work completed.** Record command dispatch, command acknowledgment, visible movement, settled crop, OCR output, and verified new rows separately. An acknowledgment is not evidence of pointer delivery or app movement. A visual shift is not evidence of complete coverage.
4. **Keep one input owner; parallelize file work.** A proposed capture producer stages numbered local crops with overlap. OCR workers may finish out of order; a local queue and single writer preserve ordering, prevent duplicate commits, and surface gaps. Results lacking reliable row boundaries or attribution stay in review. Never replay a gesture after a restart. Optional local model processing does not need input control or network access.
5. **Handle hard failures on the right device.** A separate ESP32-S3 compile probe subscribed the bridge task to the task watchdog and checked in only after completed loop work. A watchdog reset is a recovery mechanism, not a performance optimization. Verify on a bench that a deliberate stall resets, a healthy idle or detached link does not, and reboot resumes disarmed without replay.

## Evidence so far

- A separate macOS candidate built successfully. Its detector passed 491 synthetic row-signature cases including true shifts, stationary and local changes, overlays, and ambiguous repeated patterns. This is not a live window-capture or Kingshot qualification.
- The standalone local queue passed 12 offline tests including gap handling, overlap, bounded backlog, restart and raw OCR review.
- Initial OCR settings missed Traditional Chinese text in a generated mixed-language image. Changing language priority and enabling language detection recovered all three lines on that one fixture. This is not a multilingual accuracy result.
- The watchdog probe compiled and linked against Arduino-ESP32 2.0.17 / ESP-IDF 4.4.7. No physical reset or installed-firmware behavior was established by the compile.
- The capture monitor, local queue and proposed model worker are not a deployed end-to-end pipeline. Neither production builds nor release manifests are changed by this note.

## A useful baseline for the next test

Compare identical scroll tasks in a known neutral window and an authorized target view. Keep app version, input route, crop, window size and acceptance rules fixed. Use saved synthetic or explicitly shareable fixtures rather than publishing live chat. Report time to visible motion, time to OCR, verified unique rows per minute, missed or duplicate rows, and failure reasons. Treat a no-change frame as “movement not observed,” not as proof of end of history.

Platform references: [Apple: Capturing screen content in macOS](https://developer.apple.com/documentation/screencapturekit/capturing-screen-content-in-macos) · [Apple: Recognizing text in images](https://developer.apple.com/documentation/vision/recognizing-text-in-images) · [Espressif: ESP-IDF 4.4.7 task watchdog](https://docs.espressif.com/projects/esp-idf/en/v4.4.7/esp32s3/api-reference/system/wdts.html).

#!/bin/zsh
set -eu
cd -- "$(dirname -- "$0")/.."
stage=$(mktemp -d /tmp/hid-emu-tests.XXXXXX)
trap 'rm -rf "$stage"' EXIT
python3 Tests/test_flipper.py
swiftc -swift-version 5 Sources/BridgeSupport.swift Sources/FlipperCommands.swift Sources/MouseInput.swift Tests/input_test.swift -o "$stage/input"
"$stage/input"

swiftc -swift-version 5 Sources/FirmwareUpdate.swift Tests/firmware_test.swift -o "$stage/firmware"
"$stage/firmware"
swiftc -swift-version 5 Sources/TargetFeedback.swift Tests/target_test.swift -o "$stage/target"
"$stage/target"

swiftc -swift-version 5 Sources/TargetFeedback.swift Sources/PointerOverlay.swift Sources/TargetAnimation.swift Tests/overlay_test.swift -o "$stage/overlay"
"$stage/overlay"

swiftc -swift-version 5 Sources/CardputerStartup.swift Tests/cardputer_startup_test.swift -o "$stage/cardputer-startup"
"$stage/cardputer-startup"

swiftc -swift-version 5 Sources/CardputerStartup.swift Sources/CardputerControlMode.swift Tests/cardputer_control_test.swift -o "$stage/cardputer-control"
"$stage/cardputer-control"
cc -std=c11 -Wall -Wextra -Werror Tests/radar_layout_test.c -o "$stage/flipper-radar"
"$stage/flipper-radar"

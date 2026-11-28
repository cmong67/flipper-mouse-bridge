# HID Emu 2.3.1 (9) — pointer caption repair

The owner-supplied 2026-11-27 crash report for 2.3.0 (8) identifies MarkerView.drawQuietTarget -> NSString.sizeWithAttributes -> CoreText TAttributes::ApplyFont, ending in an Objective-C nil-object dictionary exception. The report establishes the failing path; the precise origin of the invalid font attributes is unconfirmed.

Replaced the shared Classic/Quiet caption layout with a concrete CTFont, CGColor and cached CTLine. Removed NSString measurement/drawing in both styles. Caption changes invalidate the shaped line; drawing saves/restores graphics state and clips to view bounds. Preserved the blue upward update arrow and dismissal focus fix.

Validation: full unified Tests/run.sh passed, including 640 offscreen Classic/Quiet renders with cache reuse, caption changes, empty/long/Unicode captions and screen-edge positions; asserted visible caption pixels. Optimized app build and strict signature verification passed. Prior installed build retained under Backups. Device firmware unchanged. No gameplay or mouse commands sent. Long-session recurrence remains unverified.

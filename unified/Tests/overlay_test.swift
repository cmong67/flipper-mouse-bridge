import AppKit

@main struct OverlayTests {
    static func main() {
        for preference in [false,true] {
            for connected in [false,true] {
                for ready in [false,true] {
                    precondition(Overlay.visible(preferred:preference,connected:connected,hidReady:ready) == (preference && connected && ready))
                }
            }
        }
        print("PASS: Overlay hidden when disconnected, not ready, or toggled off")
        _ = NSApplication.shared
        let view=MarkerView(frame:NSRect(x:0,y:0,width:800,height:600))
        let image=NSImage(size:view.bounds.size)
        let captions=["", "X 1234 · Y 567 · HID Emu", "Example app — 左右 ↑↓ 🖱️", String(repeating:"Long application name ",count:12)]
        for quiet in [false,true] {
            view.quiet=quiet
            for frame in 0..<320 {
                autoreleasepool {
                    view.point=NSPoint(x:frame%2 == 0 ? 4:796,y:frame%3 == 0 ? 4:596)
                    // Repeated captions exercise cached drawing; changes invalidate it.
                    view.caption=captions[(frame/4)%captions.count]
                    view.feedback=TargetFeedback(action:TargetAction.allCasesForTest[frame%7],started:ProcessInfo.processInfo.systemUptime)
                    image.lockFocus()
                    view.draw(view.bounds)
                    image.unlockFocus()
                }
            }
        }
        view.caption="Visible caption"
        image.lockFocus()
        NSColor.clear.setFill();view.bounds.fill()
        view.drawCaption(backgroundAlpha:0.8)
        image.unlockFocus()
        guard let data=image.tiffRepresentation,let bitmap=NSBitmapImageRep(data:data) else{fatalError("No rendered image")}
        var pixels=0
        for y in 0..<bitmap.pixelsHigh {for x in 0..<bitmap.pixelsWide {if (bitmap.colorAt(x:x,y:y)?.alphaComponent ?? 0)>0 {pixels+=1}}}
        precondition(pixels>50,"Caption must render visible pixels")
        print("PASS: 640 Classic/Quiet RGB renders, caption changes/cache reuse, Unicode, empty and long captions, screen edges, visible caption output")
    }
}
private extension TargetAction {
    static let allCasesForTest:[TargetAction]=[.none,.left,.right,.middle,.scrollUp,.scrollDown,.scrollLeft]
}

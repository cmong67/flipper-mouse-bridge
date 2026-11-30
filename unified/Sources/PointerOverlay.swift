import AppKit
import CoreText

final class MarkerView:NSView {
    var point=NSPoint.zero
    var caption="" {didSet{if caption != oldValue {captionLine=nil}}}
    private static let captionFont=CTFontCreateWithName("Menlo" as CFString,12,nil)
    private var captionLine:CTLine?

    // Use a concrete Core Text font and CGColor, avoiding NSString's AppKit
    // attribute conversion during drawing. Retain the shaped line between frames.
    func drawCaption(backgroundAlpha:CGFloat) {
        guard !caption.isEmpty,let context=NSGraphicsContext.current?.cgContext else{return}
        let line:CTLine
        if let cached=captionLine {line=cached}
        else {
            let attributes:[NSAttributedString.Key:Any]=[
                NSAttributedString.Key(kCTFontAttributeName as String):Self.captionFont,
                NSAttributedString.Key(kCTForegroundColorAttributeName as String):CGColor(gray:1,alpha:1)]
            line=CTLineCreateWithAttributedString(NSAttributedString(string:caption,attributes:attributes))
            captionLine=line
        }
        var ascent:CGFloat=0,descent:CGFloat=0,leading:CGFloat=0
        let width=CGFloat(CTLineGetTypographicBounds(line,&ascent,&descent,&leading))
        let height=ceil(ascent+descent+leading)
        guard width.isFinite,height.isFinite else{return}
        let x=max(6,min(point.x+27,bounds.width-width-18))
        let y=max(6,min(point.y-37,bounds.height-height-12))
        context.saveGState()
        defer{context.restoreGState()}
        context.clip(to:bounds)
        NSColor.black.withAlphaComponent(backgroundAlpha).setFill()
        NSBezierPath(roundedRect:NSRect(x:x-6,y:y-5,width:width+12,height:height+10),xRadius:5,yRadius:5).fill()
        context.textMatrix = .identity
        context.textPosition=CGPoint(x:x,y:y+descent)
        CTLineDraw(line,context)
    }
    var quiet=false
    var movement=0
    var motionAt=ProcessInfo.processInfo.systemUptime
    var feedback=TargetFeedback()
    var heldButtons=0
    override var isOpaque:Bool {false}
    override func draw(_ dirtyRect:NSRect) {
        if quiet {drawQuietTarget();return}
        let p=point
        NSColor.black.withAlphaComponent(0.65).setStroke()
        let halo=NSBezierPath(ovalIn:NSRect(x:p.x-13,y:p.y-13,width:26,height:26));halo.lineWidth=5;halo.stroke()
        NSColor.systemCyan.setStroke()
        let ring=NSBezierPath(ovalIn:NSRect(x:p.x-12,y:p.y-12,width:24,height:24));ring.lineWidth=1.5;ring.stroke()
        let cross=NSBezierPath();cross.move(to:NSPoint(x:p.x-25,y:p.y));cross.line(to:NSPoint(x:p.x-7,y:p.y));cross.move(to:NSPoint(x:p.x+7,y:p.y));cross.line(to:NSPoint(x:p.x+25,y:p.y));cross.move(to:NSPoint(x:p.x,y:p.y-25));cross.line(to:NSPoint(x:p.x,y:p.y-7));cross.move(to:NSPoint(x:p.x,y:p.y+7));cross.line(to:NSPoint(x:p.x,y:p.y+25));cross.lineWidth=1.5;cross.stroke()
        drawCaption(backgroundAlpha:0.8)
    }
}
final class Overlay {
    static func visible(preferred:Bool,connected:Bool,hidReady:Bool)->Bool {
        preferred && connected && hidReady
    }
    var windows=[NSPanel]()
    var style="Classic" {didSet{for w in windows {if let v=w.contentView as? MarkerView {v.quiet=style=="Quiet RGB";v.needsDisplay=true}}}}
    var feedback=TargetFeedback()
    var heldButtons=0
    func action(_ action:TargetAction,double:Bool=false) {
        let time=ProcessInfo.processInfo.systemUptime
        if feedback.isScroll && feedback.action==action && time-feedback.lastEvent<0.25 {feedback.lastEvent=time}
        else {feedback=TargetFeedback(action:action,started:time,doubleClick:double,lastEvent:time)}
    }
    func setEnabled(_ enabled:Bool) {
        windows.forEach{$0.orderOut(nil)};windows=[]
        guard enabled else{feedback=TargetFeedback();heldButtons=0;return}
        for screen in NSScreen.screens {
            let w=NSPanel(contentRect:screen.frame,styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
            w.isOpaque=false;w.backgroundColor = .clear;w.hasShadow=false;w.ignoresMouseEvents=true
            w.level = .floating;w.collectionBehavior=[.canJoinAllSpaces,.fullScreenAuxiliary,.ignoresCycle]
            w.hidesOnDeactivate=false;w.isReleasedWhenClosed=false;w.contentView=MarkerView(frame:NSRect(origin:.zero,size:screen.frame.size))
            if let v=w.contentView as? MarkerView {v.quiet=style=="Quiet RGB"}
            w.orderFrontRegardless();windows.append(w)
        }
    }
    func update(_ p:NSPoint,_ caption:String) {
        for w in windows {
            if let v=w.contentView as? MarkerView {
                let hidden = !w.frame.contains(p)
                if v.isHidden != hidden {v.isHidden=hidden}
                guard !hidden else {continue}
                let point=NSPoint(x:p.x-w.frame.minX,y:p.y-w.frame.minY)
                if v.point != point {
                    let dx=point.x-v.point.x,dy=point.y-v.point.y
                    v.movement=abs(dy)>=abs(dx) ? (dy>0 ? 1:2):(dx>0 ? 4:3)
                    v.motionAt=ProcessInfo.processInfo.systemUptime
                }
                v.feedback=feedback;v.heldButtons=heldButtons
                if v.point != point || v.caption != caption {v.point=point;v.caption=caption;v.needsDisplay=true}
                else if v.quiet {v.setNeedsDisplay(NSRect(x:point.x-28,y:point.y-28,width:56,height:56))}
            }
        }
    }
}

// Drags in the window of Codeblood as a hand does, and looks whether the window went along. Before that it presses the buttons at the
// side of the mouse, and looks whether they lead back and forward. Then ⌘W, which may not close it. It has to be open, with the
// repository that this is run in.
import CoreGraphics
import Foundation
import ImageIO

func seen() -> (at: CGRect, id: Int)? {
    let all = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
    for w in all where ["codeblood", "Codeblood"].contains(w[kCGWindowOwnerName as String] as? String ?? "") {
        if let b = w[kCGWindowBounds as String] as? NSDictionary, let r = CGRect(dictionaryRepresentation: b), r.height > 300 { return (r, w[kCGWindowNumber as String] as? Int ?? 0) }
    }
    return nil
}
func opened() -> (at: CGRect, id: Int) {
    if let r = seen() { return r }
    print("no window of Codeblood")
    exit(1)
}
func window() -> CGRect { opened().at }
func send(_ kind: CGEventType, _ at: CGPoint) {
    CGEvent(mouseEventSource: nil, mouseType: kind, mouseCursorPosition: at, mouseButton: .left)?.post(tap: .cghidEventTap)
    usleep(60_000)
}
func press(_ key: CGKeyCode, _ with: CGEventFlags = []) {
    for down in [true, false] {
        let e = CGEvent(keyboardEventSource: nil, virtualKey: key, keyDown: down)
        e?.flags = with
        e?.post(tap: .cghidEventTap)
        usleep(60_000)
    }
    usleep(300_000)
}
/// How far the window went when what is at `x`, `y` in it was dragged 90 points down.
func drag(_ x: CGFloat, _ y: CGFloat) -> CGFloat {
    let old = window()
    let from = CGPoint(x: old.minX + x, y: old.minY + y)
    for d in [6.0, 3.0, 0.0] { send(.mouseMoved, CGPoint(x: from.x + d, y: from.y)) }
    usleep(500_000)
    send(.leftMouseDown, from)
    for k in 1...9 { send(.leftMouseDragged, CGPoint(x: from.x, y: from.y + CGFloat(k) * 10)) }
    send(.leftMouseUp, CGPoint(x: from.x, y: from.y + 90))
    usleep(700_000)
    return hypot(window().minX - old.minX, window().minY - old.minY)
}

func run(_ program: String, _ words: [String]) {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: program)
    p.arguments = words
    try! p.run()
    p.waitUntilExit()
}
/// What the window shows, in grey and small.
func look() -> [UInt8] {
    let file = NSTemporaryDirectory() + "codeblood-look.png"
    run("/usr/sbin/screencapture", ["-x", "-o", "-l", "\(opened().id)", file])
    guard let from = CGImageSourceCreateWithURL(URL(fileURLWithPath: file) as CFURL, nil), let image = CGImageSourceCreateImageAtIndex(from, 0, nil) else {
        print("no picture of the window")
        exit(1)
    }
    var out = [UInt8](repeating: 0, count: 400 * 300)
    out.withUnsafeMutableBytes { b in
        CGContext(data: b.baseAddress, width: 400, height: 300, bitsPerComponent: 8, bytesPerRow: 400, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0)!.draw(image, in: CGRect(x: 0, y: 0, width: 400, height: 300))
    }
    return out
}
/// How many of a hundred points are not the same.
func apart(_ a: [UInt8], _ b: [UInt8]) -> Double { Double(zip(a, b).filter { abs(Int($0) - Int($1)) > 12 }.count) * 100 / Double(a.count) }
func side(_ button: Int64) {
    for kind in [CGEventType.otherMouseDown, .otherMouseUp] {
        let e = CGEvent(mouseEventSource: nil, mouseType: kind, mouseCursorPosition: middle(), mouseButton: .center)
        e?.setIntegerValueField(.mouseEventButtonNumber, value: button)
        e?.post(tap: .cghidEventTap)
        usleep(60_000)
    }
}
/// What Logitech's program sends for the same buttons: a gesture (29) that is a swipe (16), to the left (4) or the right (8), which
/// begins (1) and ends (4). Apple tells of these fields nowhere.
func swipe(_ way: Int64) {
    for phase in [1, 4] as [Int64] {
        let e = CGEvent(source: nil)
        for (field, x) in [(55, 29), (110, 16), (132, phase), (134, phase), (115, way)] as [(UInt32, Int64)] { e?.setIntegerValueField(CGEventField(rawValue: field)!, value: x) }
        e?.location = middle()
        e?.post(tap: .cghidEventTap)
        usleep(60_000)
    }
}
func middle() -> CGPoint { CGPoint(x: window().midX, y: window().midY) }

let w = window().width
var wrong = false
send(.mouseMoved, middle())
usleep(1_500_000)
let first = look()
run("/Applications/Codeblood.app/Contents/MacOS/codeblood", ["--ask", "README.md"])
usleep(3_000_000)
let second = look()
print("the two places are \(apart(first, second)) % apart")
if apart(first, second) < 2 { wrong = true }
for (name, press, back) in [("the button for back", { side(3) }, true), ("the button for forward", { side(4) }, false), ("a swipe back", { swipe(4) }, true), ("a swipe forward", { swipe(8) }, false)] as [(String, () -> Void, Bool)] {
    press()
    usleep(1_500_000)
    let now = look()
    let (a, b) = (apart(now, first), apart(now, second))
    let right = back ? a < b : b < a
    print("\(right ? "ok" : "WRONG"): \(name), \(a) % from the first place and \(b) % from the second")
    if !right { wrong = true }
}
// The tab is taken by its uppermost points. The field comes last, since it opens the palette.
for (name, x, y, goes) in [("the empty bar", w - 50, 19, true), ("a tab", 390, 43, false), ("the field", w / 2, 19, false)] as [(String, CGFloat, CGFloat, Bool)] {
    let far = drag(x, y)
    let right = (far > 20) == goes
    print("\(right ? "ok" : "WRONG"): \(name), the window went \(Int(far)) points")
    if !right { wrong = true }
}
// The palette is put away first. More presses than there are tabs, so that the last ones have none to close.
press(53)
for _ in 1...5 { press(13, .maskCommand) }
sleep(2)
_ = window()
print("ok: ⌘W, the window is still there")
// This one does close it, which shows that the keys get there at all.
press(13, [.maskCommand, .maskShift])
sleep(2)
let gone = seen() == nil
print("\(gone ? "ok" : "WRONG"): ⇧⌘W, the window is \(gone ? "gone" : "still there")")
if !gone { wrong = true }
exit(wrong ? 1 : 0)

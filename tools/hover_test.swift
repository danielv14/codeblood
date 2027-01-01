// Moves the pointer over a row of the side bar as a hand does, and looks whether all of the row lights up, wherever on it the pointer
// is, and whether no box comes up over the rows under it. Codeblood has to be open, with a repository that has many files.
import AppKit
import CoreGraphics

func window() -> CGRect {
    let all = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
    for w in all where ["codeblood", "Codeblood"].contains(w[kCGWindowOwnerName as String] as? String ?? "") {
        if let b = w[kCGWindowBounds as String] as? NSDictionary, let r = CGRect(dictionaryRepresentation: b), r.height > 300 { return r }
    }
    print("no window of Codeblood")
    exit(1)
}
/// To `x`, `y` in the window, the last bit in small steps.
func point(_ x: CGFloat, _ y: CGFloat) {
    let w = window()
    for d in [6.0, 3.0, 0.0] as [CGFloat] {
        CGEvent(mouseEventSource: nil, mouseType: .mouseMoved, mouseCursorPosition: CGPoint(x: w.minX + x + d, y: w.minY + y), mouseButton: .left)?.post(tap: .cghidEventTap)
        usleep(60_000)
    }
}
func key(_ code: CGKeyCode, _ flags: CGEventFlags = []) {
    for down in [true, false] {
        let e = CGEvent(keyboardEventSource: nil, virtualKey: code, keyDown: down)
        e?.flags = flags
        e?.post(tap: .cghidEventTap)
        usleep(60_000)
    }
}
/// The screen as it is now, without the pointer.
func picture() -> NSBitmapImageRep {
    let file = NSTemporaryDirectory() + "codeblood-hover.png"
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
    p.arguments = ["-x", file]
    try? p.run()
    p.waitUntilExit()
    guard let d = FileManager.default.contents(atPath: file), let b = NSBitmapImageRep(data: d) else {
        print("no picture of the screen")
        exit(1)
    }
    return b
}
/// How light it is at `x`, `y` in the window, from 0 to 255.
func light(_ b: NSBitmapImageRep, _ x: CGFloat, _ y: CGFloat) -> CGFloat {
    let (w, scale) = (window(), CGFloat(b.pixelsWide) / CGDisplayBounds(CGMainDisplayID()).width)
    guard let c = b.colorAt(x: Int((w.minX + x) * scale), y: Int((w.minY + y) * scale)) else { return 0 }
    return (c.redComponent + c.greenComponent + c.blueComponent) * 85
}

// The list of files, and a row far down in it. At `side` its row has no letters.
// What is open over the window goes first.
key(53)
key(18, .maskCommand)
usleep(1_500_000)
let (y, side): (CGFloat, CGFloat) = (window().height * 0.6, 338)
point(700, y)
usleep(700_000)
let before = picture()
var wrong = false
for x in stride(from: CGFloat(100), through: 345, by: 35) {
    point(x, y)
    // Longer than a box waits before it comes up.
    usleep(900_000)
    let now = picture()
    let more = light(now, side, y) - light(before, side, y)
    var box = false
    for down in stride(from: CGFloat(30), through: 60, by: 3) { for at in stride(from: CGFloat(100), through: 345, by: 3) { if abs(light(now, at, y + down) - light(before, at, y + down)) > 4 { box = true } } }
    let right = more > 5 && !box
    print("\(right ? "ok" : "WRONG"): at \(Int(x)) the row is \(Int(more)) lighter\(box ? ", and there is a box under it" : "")")
    if !right { wrong = true }
}
exit(wrong ? 1 : 0)

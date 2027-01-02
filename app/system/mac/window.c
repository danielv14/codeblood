// What the toolkit has no call for. Elsewhere than on a Mac it does nothing.
#include <stdint.h>

#ifdef __APPLE__
#include <stdbool.h>
#include <objc/message.h>
#include <objc/runtime.h>

// Both on the main thread, for every window, with one argument of a word's size. They give how many windows there are.
static uint64_t tell(const char *what, long with) {
    id app = ((id (*)(Class, SEL))objc_msgSend)(objc_getClass("NSApplication"), sel_registerName("sharedApplication"));
    id all = ((id (*)(id, SEL))objc_msgSend)(app, sel_registerName("windows"));
    unsigned long n = ((unsigned long (*)(id, SEL))objc_msgSend)(all, sel_registerName("count"));
    for (unsigned long i = 0; i < n; i++) {
        id window = ((id (*)(id, SEL, unsigned long))objc_msgSend)(all, sel_registerName("objectAtIndex:"), i);
        ((void (*)(id, SEL, long))objc_msgSend)(window, sel_registerName(what), with);
    }
    return n;
}
// Whether the window goes along when its top is dragged.
uint64_t codeblood_movable(uint64_t on) { return tell("setMovable:", on ? YES : NO); }
// NSWindowToolbarStyleUnifiedCompact: the top, with the three buttons in its middle, is 38 points high and not 52.
uint64_t codeblood_compact(void) { return tell("setToolbarStyle:", 4); }

// The buttons at the side of a mouse. The toolkit knows only the first three. Most mice send them as buttons 3 and 4, but Logitech's
// own program makes three fingers that swipe of them. All of this is on the main thread.
extern uint64_t blood_ui_post_event(uint64_t host, uint64_t kind, uint64_t mods, int64_t a, int64_t b);
enum { OTHER_MOUSE_DOWN = 25, GESTURE = 29, SWIPE = 31, PHASE_ENDED = 8 };
static uint64_t shown_in, wakes;
// How many times back, less how many times forward, since the window last asked.
static long steps;
static unsigned long ask(id event, const char *what) { return ((unsigned long (*)(id, SEL))objc_msgSend)(event, sel_registerName(what)); }
static id hear(id event) {
    unsigned long type = ask(event, "type");
    long step = 0;
    if (type == OTHER_MOUSE_DOWN) {
        unsigned long button = ask(event, "buttonNumber");
        step = button == 3 ? 1 : button == 4 ? -1 : 0;
    } else if (type == SWIPE && ask(event, "phase") == PHASE_ENDED) {
        double x = ((double (*)(id, SEL))objc_msgSend)(event, sel_registerName("deltaX"));
        step = x > 0 ? 1 : x < 0 ? -1 : 0;
    }
    steps += step;
    if (step) blood_ui_post_event(shown_in, wakes, 0, 0, 0);
    return event;
}
// The next press on one of them: 1 is back, 2 is forward, 0 is none. The first call begins to listen. `tick`: the event that wakes the window.
uint64_t codeblood_side(uint64_t host, uint64_t tick) {
    if (!shown_in) {
        unsigned long mask = 1ul << OTHER_MOUSE_DOWN | 1ul << GESTURE | 1ul << SWIPE;
        ((id (*)(Class, SEL, unsigned long, id (^)(id)))objc_msgSend)(objc_getClass("NSEvent"), sel_registerName("addLocalMonitorForEventsMatchingMask:handler:"), mask, ^(id event) { return hear(event); });
    }
    shown_in = host;
    wakes = tick;
    if (steps > 0) { steps--; return 1; }
    if (steps < 0) { steps++; return 2; }
    return 0;
}
// How large a window can be on the screen with the menu bar or the keyboard, without the Dock: the width above the lower 32 bits.
// It is asked before there is a window. A rectangle comes back this way only on Apple's own chips, which Blood builds for.
uint64_t codeblood_room(void) {
    typedef struct { double x, y, w, h; } Rect;
    id screen = ((id (*)(Class, SEL))objc_msgSend)(objc_getClass("NSScreen"), sel_registerName("mainScreen"));
    if (!screen) return 0;
    Rect r = ((Rect (*)(id, SEL))objc_msgSend)(screen, sel_registerName("visibleFrame"));
    return (uint64_t)r.w << 32 | (uint64_t)r.h;
}
static id text(const char *s) { return ((id (*)(Class, SEL, const char *))objc_msgSend)(objc_getClass("NSString"), sel_registerName("stringWithUTF8String:"), s); }
// Whether the Mac is set to dark now, also when it changes by itself during the day. The setting is there only when it is dark. What the
// windows say of themselves is no answer, since they wear what the person chose here.
uint64_t codeblood_dark(void) {
    id all = ((id (*)(Class, SEL))objc_msgSend)(objc_getClass("NSUserDefaults"), sel_registerName("standardUserDefaults"));
    return ((id (*)(id, SEL, id))objc_msgSend)(all, sel_registerName("stringForKey:"), text("AppleInterfaceStyle")) ? 1 : 0;
}
// The toolkit does this for its window. Menus and boxes of the program's own would still be as the Mac is.
uint64_t codeblood_wear(uint64_t dark) {
    id app = ((id (*)(Class, SEL))objc_msgSend)(objc_getClass("NSApplication"), sel_registerName("sharedApplication"));
    id how = ((id (*)(Class, SEL, id))objc_msgSend)(objc_getClass("NSAppearance"), sel_registerName("appearanceNamed:"), text(dark ? "NSAppearanceNameDarkAqua" : "NSAppearanceNameAqua"));
    ((void (*)(id, SEL, id))objc_msgSend)(app, sel_registerName("setAppearance:"), how);
    return 1;
}
// NSWindowOcclusionStateVisible. The toolkit goes on with what moves at 60 times a second behind other windows too.
uint64_t codeblood_seen(void) {
    id app = ((id (*)(Class, SEL))objc_msgSend)(objc_getClass("NSApplication"), sel_registerName("sharedApplication"));
    id all = ((id (*)(id, SEL))objc_msgSend)(app, sel_registerName("windows"));
    unsigned long n = ask(all, "count");
    for (unsigned long i = 0; i < n; i++) {
        id window = ((id (*)(id, SEL, unsigned long))objc_msgSend)(all, sel_registerName("objectAtIndex:"), i);
        if (ask(window, "occlusionState") & 2) return 1;
    }
    return 0;
}
// The toolkit forbids font smoothing just before it draws a letter for its store, and has no setting for it. This is found before the
// call of the same name in CoreGraphics, which only the toolkit's own code calls by it, and asks for it instead. A letter that is in
// the store stays as it is until its font is loaded again.
extern void CGContextSetShouldSmoothFonts(void *context, bool on);
static bool smooth = true;
void CGContextSetAllowsFontSmoothing(void *context, bool on);
void CGContextSetAllowsFontSmoothing(void *context, bool on) {
    (void)on;
    CGContextSetShouldSmoothFonts(context, smooth);
}
uint64_t codeblood_smooth(uint64_t on) { smooth = on != 0; return 1; }
#else
uint64_t codeblood_smooth(uint64_t on) { return on; }
uint64_t codeblood_seen(void) { return 1; }
uint64_t codeblood_dark(void) { return 1; }
uint64_t codeblood_wear(uint64_t dark) { return dark & 0; }
uint64_t codeblood_movable(uint64_t on) { return on; }
uint64_t codeblood_compact(void) { return 0; }
uint64_t codeblood_side(uint64_t host, uint64_t tick) { return (host | tick) & 0; }
uint64_t codeblood_room(void) { return 0; }
#endif

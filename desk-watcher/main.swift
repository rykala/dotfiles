import CoreGraphics
import Foundation
import IOKit

let externalKeyboard = ["VendorID": 0x46d, "ProductID": 0xc548]

let swapTildeAndShiftNeighbour = """
    {"UserKeyMapping":[\
    {"HIDKeyboardModifierMappingSrc":0x700000064,"HIDKeyboardModifierMappingDst":0x700000035},\
    {"HIDKeyboardModifierMappingSrc":0x700000035,"HIDKeyboardModifierMappingDst":0x700000064}]}
    """

func run(_ executable: String, _ arguments: [String]) {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: executable)
    process.arguments = arguments
    do {
        try process.run()
        process.waitUntilExit()
    } catch {
        FileHandle.standardError.write("\(executable) failed: \(error)\n".data(using: .utf8)!)
    }
}

var pendingDockRestart: DispatchWorkItem?

func restartDockOnceDisplaysSettle() {
    pendingDockRestart?.cancel()
    let restart = DispatchWorkItem { run("/usr/bin/killall", ["Dock"]) }
    pendingDockRestart = restart
    DispatchQueue.main.asyncAfter(deadline: .now() + 3, execute: restart)
}

func remapExternalKeyboard() {
    let matching = String(data: try! JSONSerialization.data(withJSONObject: externalKeyboard), encoding: .utf8)!
    // The registry publishes the service before hidutil's event system sees it.
    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
        run("/usr/bin/hidutil", ["property", "--matching", matching, "--set", swapTildeAndShiftNeighbour])
    }
}

func drainedAny(_ iterator: io_iterator_t) -> Bool {
    var found = false
    while case let service = IOIteratorNext(iterator), service != 0 {
        IOObjectRelease(service)
        found = true
    }
    return found
}

CGDisplayRegisterReconfigurationCallback({ _, flags, _ in
    if flags.contains(.addFlag) || flags.contains(.removeFlag) {
        restartDockOnceDisplaysSettle()
    }
}, nil)

let notificationPort = IONotificationPortCreate(kIOMainPortDefault)
CFRunLoopAddSource(
    CFRunLoopGetMain(),
    IONotificationPortGetRunLoopSource(notificationPort).takeUnretainedValue(),
    .defaultMode
)

let keyboardMatching = IOServiceMatching("IOHIDEventService") as NSMutableDictionary
keyboardMatching.addEntries(from: externalKeyboard)

var keyboardIterator: io_iterator_t = 0
IOServiceAddMatchingNotification(
    notificationPort,
    kIOFirstMatchNotification,
    keyboardMatching,
    { _, iterator in
        if drainedAny(iterator) { remapExternalKeyboard() }
    },
    nil,
    &keyboardIterator
)
if drainedAny(keyboardIterator) { remapExternalKeyboard() }

RunLoop.main.run()

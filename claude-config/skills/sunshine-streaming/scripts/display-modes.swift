import CoreGraphics
import Foundation

var count: UInt32 = 0
CGGetActiveDisplayList(0, nil, &count)
var ids = [CGDirectDisplayID](repeating: 0, count: Int(count))
CGGetActiveDisplayList(count, &ids, &count)

// ask for the low-res (non-HiDPI duplicate) modes too, or they are hidden
let opts = [kCGDisplayShowDuplicateLowResolutionModes as String: kCFBooleanTrue!] as CFDictionary

for id in ids {
    let cur = CGDisplayCopyDisplayMode(id)
    print("=== display id \(id)  current: \(cur.map { "\($0.pixelWidth)x\($0.pixelHeight) px / \($0.width)x\($0.height) pt" } ?? "?") ===")
    guard let modes = CGDisplayCopyAllDisplayModes(id, opts) as? [CGDisplayMode] else { continue }
    var rows: [(Int, Int, Int, Int, Double, Bool)] = []
    for m in modes {
        let hidpi = m.pixelWidth > m.width
        rows.append((m.width, m.height, m.pixelWidth, m.pixelHeight, m.refreshRate, hidpi))
    }
    rows.sort { ($0.0, $0.2) < ($1.0, $1.2) }
    print(String(format: "  %-14s %-14s %-7s %s", ("UI (pt)" as NSString).utf8String!,
                 ("pixels" as NSString).utf8String!, ("Hz" as NSString).utf8String!,
                 ("HiDPI?" as NSString).utf8String!))
    var seen = Set<String>()
    for r in rows {
        let key = "\(r.0)x\(r.1)/\(r.2)x\(r.3)"
        if seen.contains(key) { continue }
        seen.insert(key)
        print(String(format: "  %-14@ %-14@ %-7@ %@",
                     "\(r.0)x\(r.1)" as NSString, "\(r.2)x\(r.3)" as NSString,
                     (r.4 > 0 ? String(format: "%.0f", r.4) : "-") as NSString,
                     (r.5 ? "YES" : "no") as NSString))
    }
}

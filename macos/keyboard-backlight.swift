// keyboard-backlight: turn off the MacBook keyboard backlight.
//
// macOS has no public API or `defaults` key for this; it uses the private
// CoreBrightness framework (the same one Control Center's slider uses).
// Sets brightness to 0 and disables "Adjust keyboard brightness in low light",
// so ambient light doesn't turn it back on.
//
// Usage: swift keyboard-backlight.swift   (no-op on Macs without a backlight)
import Foundation

guard let bundle = Bundle(path: "/System/Library/PrivateFrameworks/CoreBrightness.framework"),
      bundle.load(),
      let cls = NSClassFromString("KeyboardBrightnessClient") as? NSObject.Type
else {
  FileHandle.standardError.write("keyboard-backlight: CoreBrightness not available\n".data(using: .utf8)!)
  exit(1)
}
let client = cls.init()

func imp<T>(_ name: String, as _: T.Type) -> T? {
  let sel = NSSelectorFromString(name)
  guard client.responds(to: sel), let m = class_getInstanceMethod(cls, sel) else { return nil }
  return unsafeBitCast(method_getImplementation(m), to: T.self)
}

typealias CopyIDs = @convention(c) (AnyObject, Selector) -> Unmanaged<NSArray>?
typealias SetFloat = @convention(c) (AnyObject, Selector, Float, UInt64) -> Bool
typealias SetBool = @convention(c) (AnyObject, Selector, Bool, UInt64) -> Bool

guard let copyIDs = imp("copyKeyboardBacklightIDs", as: CopyIDs.self),
      let setBrightness = imp("setBrightness:forKeyboard:", as: SetFloat.self)
else {
  FileHandle.standardError.write("keyboard-backlight: unsupported macOS version\n".data(using: .utf8)!)
  exit(1)
}
let enableAuto = imp("enableAutoBrightness:forKeyboard:", as: SetBool.self)

let ids = (copyIDs(client, NSSelectorFromString("copyKeyboardBacklightIDs"))?.takeRetainedValue() as? [NSNumber]) ?? []
if ids.isEmpty {
  print("keyboard-backlight: no keyboard backlight found, nothing to do")
  exit(0)
}
for id in ids {
  let kb = id.uint64Value
  _ = enableAuto?(client, NSSelectorFromString("enableAutoBrightness:forKeyboard:"), false, kb)
  _ = setBrightness(client, NSSelectorFromString("setBrightness:forKeyboard:"), 0, kb)
}
print("keyboard-backlight: turned off (\(ids.count) keyboard)")

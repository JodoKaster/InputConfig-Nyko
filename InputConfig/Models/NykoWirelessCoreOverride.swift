import Foundation

/// Tier A override for the Nyko Wireless Core in Android mode (Home + A).
///
/// The pad reports as vendor 0x1949, product 0x0402, firmware 1.1.11,
/// Bluetooth address 98:B6:E9:73:0B:FB, product name "Pro Controller".
/// Those IDs match the SDL GameControllerDB "Manba One" row (GUID
/// 0300000049190000020400001b010000), whose trigger entries are
/// `lefttrigger:a5, righttrigger:a4` — so SDL puts the pad's right stick
/// on InputConfig slots 4 and 5, decoded unipolar (0 to 1, resting at
/// 0.50), and the LT/RT mirror holds buttons 6 and 7 down at rest. The
/// pad's real triggers are the unmapped axes that land on the extra
/// slots 7 and 8, resting at -1.00 (a 0..1 trigger decoded bipolar).
///
/// The earlier 057E:2009 guess (a Switch Pro clone) was wrong: the Nyko
/// presents as 1949:0402, which is why no Switch Pro row ever matched
/// it. The override is keyed on vendor/product only. Firmware 1.1.11
/// is recorded here for reference, not matched on: how macOS encodes
/// it in the IOHID version number has not been confirmed, and SDL's
/// row for these IDs carries version 0x011b. If the pad ever reports
/// a second firmware, add a version check to `matches`.
///
/// Scope: Tier A only. Slots 4 and 5 decode bipolar and lose their
/// trigger behaviour for this pad; the real triggers on slots 7 and 8
/// are left alone (their ranges are unconfirmed), and the editor still
/// names 4 and 5 "Left trigger"/"Right trigger".
enum NykoWirelessCoreOverride {

    /// Vendor and product IDs, from the pad itself (Settings > Devices).
    static let vendorID: Int32 = 0x1949
    static let productID: Int32 = 0x0402

    /// Firmware as reported on Luke's pad. Recorded, not matched on (see above).
    static let firmwareVersion = "1.1.11"

    /// The slots that are the right stick on this pad, not triggers.
    static let rightStickSlots: Set<Int> = [4, 5]

    static func matches(vendorID: Int32, productID: Int32) -> Bool {
        vendorID == Self.vendorID && productID == Self.productID
    }

    static func matches(mapping: SDLGameControllerDB.Mapping) -> Bool {
        matches(vendorID: mapping.vendorID, productID: mapping.productID)
    }

    /// Live while a matching pad is connected in this session. Set when
    /// the pad is opened in RawHIDGamepadService, cleared when the last
    /// matching pad is detached. The editor's direction and trigger
    /// gates are static and carry no device, so they read this instead
    /// of the layout. While it is set, a second pad's axes 4 and 5 also
    /// offer "-" rows in the editor; those rows simply never fire on a
    /// real trigger (its own layout still decodes it 0 to 1), and the
    /// flag clears when the Nyko leaves. The engine never reads this
    /// flag: it reads each slot's own layout plan.
    nonisolated(unsafe) static var active = false
}

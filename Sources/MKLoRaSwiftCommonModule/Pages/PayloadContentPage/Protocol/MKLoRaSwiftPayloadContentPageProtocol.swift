//
//  MKLoRaSwiftPayloadContentPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit

public protocol MKLoRaSwiftPayloadContentPageProtocol: AnyObject {

    func beaconContentViewController() -> UIViewController?

    func uidContentViewController() -> UIViewController?

    func urlContentViewController() -> UIViewController?

    func tlmContentViewController() -> UIViewController?

    func bxpBeaconContentViewController() -> UIViewController?

    func bxpInfoContentViewController() -> UIViewController?

    func bxpAccContentViewController() -> UIViewController?

    func bxpTHContentViewController() -> UIViewController?

    func bxpButtonContentViewController() -> UIViewController?

    func bxpTagContentViewController() -> UIViewController?

    func otherContentViewController() -> UIViewController?

    func tofContentViewController() -> UIViewController?

    func pirContentViewController() -> UIViewController?

    func nanoBeaconContentViewController() -> UIViewController?

    /// Whether to display NanoBeacon content. The default is YES.
    func payloadContentPageShowNanoBeacon() -> Bool
}

public extension MKLoRaSwiftPayloadContentPageProtocol {

    func beaconContentViewController() -> UIViewController? { nil }

    func uidContentViewController() -> UIViewController? { nil }

    func urlContentViewController() -> UIViewController? { nil }

    func tlmContentViewController() -> UIViewController? { nil }

    func bxpBeaconContentViewController() -> UIViewController? { nil }

    func bxpInfoContentViewController() -> UIViewController? { nil }

    func bxpAccContentViewController() -> UIViewController? { nil }

    func bxpTHContentViewController() -> UIViewController? { nil }

    func bxpButtonContentViewController() -> UIViewController? { nil }

    func bxpTagContentViewController() -> UIViewController? { nil }

    func otherContentViewController() -> UIViewController? { nil }

    func tofContentViewController() -> UIViewController? { nil }

    func pirContentViewController() -> UIViewController? { nil }

    func nanoBeaconContentViewController() -> UIViewController? { nil }

    func payloadContentPageShowNanoBeacon() -> Bool { true }
}

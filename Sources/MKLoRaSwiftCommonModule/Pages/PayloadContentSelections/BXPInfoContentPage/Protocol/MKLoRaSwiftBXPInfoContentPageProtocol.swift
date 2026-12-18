//
//  MKLoRaSwiftBXPInfoContentPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftBXPInfoContentPageProtocol: AnyObject {

    var txPower: Bool { get set }

    var rangingData: Bool { get set }

    var advInterval: Bool { get set }

    var battery: Bool { get set }

    var deviceProperty: Bool { get set }

    var switchStatus: Bool { get set }

    var firmwareVersion: Bool { get set }

    var deviceName: Bool { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    // MARK: - 扩展字段（部分设备支持）

    func contentPageShowExtendedFields() -> Bool

    var macAddress: Bool { get set }

    var rssi: Bool { get set }

    var timestamp: Bool { get set }

    var advertising: Bool { get set }

    var response: Bool { get set }
}

public extension MKLoRaSwiftBXPInfoContentPageProtocol {

    func contentPageShowExtendedFields() -> Bool { false }

    var macAddress: Bool {
        get { false }
        set {}
    }

    var rssi: Bool {
        get { false }
        set {}
    }

    var timestamp: Bool {
        get { false }
        set {}
    }

    var advertising: Bool {
        get { false }
        set {}
    }

    var response: Bool {
        get { false }
        set {}
    }
}

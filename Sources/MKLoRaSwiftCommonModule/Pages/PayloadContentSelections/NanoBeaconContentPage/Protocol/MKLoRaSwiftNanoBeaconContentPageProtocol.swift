//
//  MKLoRaSwiftNanoBeaconContentPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftNanoBeaconContentPageProtocol: AnyObject {

    var mfgID: Bool { get set }

    var advType: Bool { get set }

    var voltage: Bool { get set }

    var temperature: Bool { get set }

    var secCnt: Bool { get set }

    var triggerStatus: Bool { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    // MARK: - 扩展字段（部分设备支持）

    var macAddress: Bool { get set }

    var rssi: Bool { get set }

    var timestamp: Bool { get set }

    var advertising: Bool { get set }

    var response: Bool { get set }

    func contentPageShowExtendedFields() -> Bool
}

public extension MKLoRaSwiftNanoBeaconContentPageProtocol {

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

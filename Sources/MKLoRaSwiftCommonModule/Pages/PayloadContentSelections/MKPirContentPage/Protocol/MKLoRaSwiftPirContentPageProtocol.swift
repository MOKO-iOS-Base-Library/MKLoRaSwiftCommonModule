//
//  MKLoRaSwiftPirContentPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftPirContentPageProtocol: AnyObject {

    var pirDelayResponse: Bool { get set }

    var doorStatus: Bool { get set }

    var sensorSensitivity: Bool { get set }

    var sensorDetection: Bool { get set }

    var battery: Bool { get set }

    var major: Bool { get set }

    var minor: Bool { get set }

    var rssi1m: Bool { get set }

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

public extension MKLoRaSwiftPirContentPageProtocol {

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

//
//  MKLoRaSwiftTofContentPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftTofContentPageProtocol: AnyObject {

    var macAddress: Bool { get set }

    var rssi: Bool { get set }

    var timestamp: Bool { get set }

    var mfg: Bool { get set }

    var beacon: Bool { get set }

    var battery: Bool { get set }

    var ranging: Bool { get set }

    var user: Bool { get set }

    var subType: Bool { get set }

    var deviceName: Bool { get set }

    var advertising: Bool { get set }

    var response: Bool { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func contentPageShowExtendedFields() -> Bool
}

public extension MKLoRaSwiftTofContentPageProtocol {

    func contentPageShowExtendedFields() -> Bool { false }
}

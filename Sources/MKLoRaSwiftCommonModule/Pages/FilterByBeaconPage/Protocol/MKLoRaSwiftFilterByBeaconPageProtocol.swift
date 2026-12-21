//
//  MKLoRaSwiftFilterByBeaconPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import Foundation

public enum MKLoRaSwiftFilterByBeaconPageType: Int {
    case beacon
    case bxpBeacon
    case bxpBeaconAcc
}

public protocol MKLoRaSwiftFilterByBeaconPageProtocol: AnyObject {

    var pageTitle: String { get set }

    var pageType: MKLoRaSwiftFilterByBeaconPageType { get set }

    var isOn: Bool { get set }

    var uuid: String { get set }

    var minMajor: String { get set }

    var maxMajor: String { get set }

    var minMinor: String { get set }

    var maxMinor: String { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
}

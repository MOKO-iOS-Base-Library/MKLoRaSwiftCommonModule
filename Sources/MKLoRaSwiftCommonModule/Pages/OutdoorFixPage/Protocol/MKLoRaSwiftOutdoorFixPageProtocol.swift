//
//  MKLoRaSwiftOutdoorFixPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftOutdoorFixPageProtocol: AnyObject {

    /// Outdoor BLE Report Interval (Mins)
    var bleInterval: String { get set }

    /// Outdoor GPS Report Interval (Mins)
    var gpsInterval: String { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
}

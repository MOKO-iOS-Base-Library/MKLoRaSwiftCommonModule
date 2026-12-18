//
//  MKLoRaSwiftPeriodicScanPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftPeriodicScanPageProtocol: AnyObject {

    var scanDuration: String { get set }

    var scanInterval: String { get set }

    var reportInterval: String { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
}

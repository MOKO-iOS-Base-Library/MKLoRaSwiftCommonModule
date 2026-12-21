//
//  MKLoRaSwiftFilterByBXPButtonPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import Foundation

public protocol MKLoRaSwiftFilterByBXPButtonPageProtocol: AnyObject {

    var pageTitle: String { get set }

    var isOn: Bool { get set }

    var singlePress: Bool { get set }

    var doublePress: Bool { get set }

    var longPress: Bool { get set }

    var abnormal: Bool { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
}

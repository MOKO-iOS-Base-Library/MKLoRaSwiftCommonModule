//
//  MKLoRaSwiftFilterByUIDPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import UIKit

public protocol MKLoRaSwiftFilterByUIDPageProtocol: AnyObject {

    var pageTitle: String? { get set }

    var isOn: Bool { get set }

    var namespaceID: String? { get set }

    var instanceID: String? { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
}

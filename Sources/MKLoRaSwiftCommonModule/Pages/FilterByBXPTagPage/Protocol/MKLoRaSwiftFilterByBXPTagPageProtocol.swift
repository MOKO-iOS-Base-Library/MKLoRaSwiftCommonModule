//
//  MKLoRaSwiftFilterByBXPTagPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import Foundation

public protocol MKLoRaSwiftFilterByBXPTagPageProtocol: AnyObject {

    var pageTitle: String { get set }

    var isOn: Bool { get set }

    var precise: Bool { get set }

    var reverse: Bool { get set }

    var tagIDList: [String] { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(tagIDList: [String],
                    sucBlock: @escaping () -> Void,
                    failedBlock: @escaping (NSError) -> Void)
}

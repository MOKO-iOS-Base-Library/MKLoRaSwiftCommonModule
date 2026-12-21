//
//  MKLoRaSwiftFilterByTofPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import Foundation

public protocol MKLoRaSwiftFilterByTofPageProtocol: AnyObject {

    var pageTitle: String { get set }

    var isOn: Bool { get set }

    var codeList: [String] { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(codeList: [String],
                    sucBlock: @escaping () -> Void,
                    failedBlock: @escaping (NSError) -> Void)
}

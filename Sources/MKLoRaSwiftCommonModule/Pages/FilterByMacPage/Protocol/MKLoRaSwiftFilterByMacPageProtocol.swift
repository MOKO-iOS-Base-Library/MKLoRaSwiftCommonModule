//
//  MKLoRaSwiftFilterByMacPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import UIKit

public protocol MKLoRaSwiftFilterByMacPageProtocol: AnyObject {

    var pageTitle: String? { get set }

    var match: Bool { get set }

    var filter: Bool { get set }

    var macList: [String] { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(macList: [String], sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
}

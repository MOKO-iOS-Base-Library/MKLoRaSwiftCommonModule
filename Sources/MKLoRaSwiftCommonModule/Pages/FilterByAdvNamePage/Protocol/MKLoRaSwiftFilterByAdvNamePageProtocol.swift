//
//  MKLoRaSwiftFilterByAdvNamePageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import UIKit

public protocol MKLoRaSwiftFilterByAdvNamePageProtocol: AnyObject {

    var pageTitle: String? { get set }

    var match: Bool { get set }

    var filter: Bool { get set }

    var nameList: [String] { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(nameList: [String], sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
}

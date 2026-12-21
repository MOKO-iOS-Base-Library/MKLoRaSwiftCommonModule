//
//  MKLoRaSwiftFilterByPirPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import Foundation

public protocol MKLoRaSwiftFilterByPirPageProtocol: AnyObject {

    var pageTitle: String { get set }

    var isOn: Bool { get set }

    /// 0:Low delay     1:Medium delay      2:High delay   3:All
    var delayStatus: Int { get set }

    /// 0:Close  1:Open  2:All
    var doorStatus: Int { get set }

    /// 0:Low 1:Medium 2:High 3:All
    var sensitivity: Int { get set }

    /// 0: No motion detected  1:Motion detected   2:All
    var detection: Int { get set }

    var minMajor: String { get set }

    var maxMajor: String { get set }

    var minMinor: String { get set }

    var maxMinor: String { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
}

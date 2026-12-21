//
//  MKLoRaSwiftFilterByOtherPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import Foundation

public enum MKLoRaSwiftFilterByOtherType: Int {
    /// Filter by A condition.
    case a
    /// Filter by A & B condition.
    case ab
    /// Filter by A | B condition.
    case aOrB
    /// Filter by A & B & C condition.
    case abc
    /// Filter by (A & B) | C condition.
    case abOrC
    /// Filter by A | B | C condition.
    case aOrBOrC
}

public protocol MKLoRaSwiftFilterByOtherPageProtocol: AnyObject {

    var pageTitle: String { get set }

    var isOn: Bool { get set }

    /// 0:A  1:A & B  2:A | B  3:A & B & C  4:(A & B) | C  5:A | B | C
    var relationship: Int { get set }

    var rawDataList: [[String: Any]] { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configWithRawDataList(_ list: [MKLoRaSwiftFilterRawAdvDataModel],
                               relationship: MKLoRaSwiftFilterByOtherType,
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (NSError) -> Void)
}

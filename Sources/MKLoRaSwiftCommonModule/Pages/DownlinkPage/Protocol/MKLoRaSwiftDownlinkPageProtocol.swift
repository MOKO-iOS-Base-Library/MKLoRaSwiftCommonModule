//
//  MKLoRaSwiftDownlinkPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftDownlinkPageProtocol: AnyObject {

    /// Positioning Strategy，索引对应 strategyDataList 中的可选项
    var positioningStrategy: Int { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    // MARK: - Optional

    /// Positioning Strategy 下拉列表（默认 ["BLE","GPS","BLE+GPS","BLE*GPS"]）
    var strategyDataList: [String] { get }
}

public extension MKLoRaSwiftDownlinkPageProtocol {

    var strategyDataList: [String] { ["BLE", "GPS", "BLE+GPS", "BLE*GPS"] }
}

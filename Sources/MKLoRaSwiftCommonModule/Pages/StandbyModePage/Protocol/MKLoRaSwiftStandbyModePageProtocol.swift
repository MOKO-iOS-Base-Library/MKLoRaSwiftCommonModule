//
//  MKLoRaSwiftStandbyModePageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftStandbyModePageProtocol: MKLoRaSwiftDeviceModePageBaseProtocol {

    /// Positioning Strategy，索引对应 strategyDataList 中的可选项
    var strategy: Int { get set }

    // MARK: - Optional

    /// Positioning Strategy 下拉列表，不实现时使用默认列表
    var strategyDataList: [String] { get }
}

public extension MKLoRaSwiftStandbyModePageProtocol {

    var strategyDataList: [String] {
        ["BLE", "GPS", "BLE+GPS", "BLE*GPS"]
    }
}

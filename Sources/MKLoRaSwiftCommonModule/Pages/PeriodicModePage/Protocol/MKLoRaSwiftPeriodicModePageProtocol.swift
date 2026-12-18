//
//  MKLoRaSwiftPeriodicModePageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftPeriodicModePageProtocol: MKLoRaSwiftDeviceModePageBaseProtocol {

    /// Positioning Strategy，索引对应 strategyDataList 中的可选项
    var strategy: Int { get set }

    var interval: String { get set }

    // MARK: - Optional

    /// Positioning Strategy 下拉列表，不实现时使用默认列表
    var strategyDataList: [String] { get }

    /// 是否隐藏 Positioning Strategy 行，默认 false
    var hideStrategy: Bool { get }

    /// Report Interval 占位提示，不实现时使用默认值
    var intervalPlaceholder: String { get }

    /// Report Interval 单位，不实现时使用默认值
    var intervalUnit: String { get }

    /// 页面标题，不实现时使用默认值
    var pageTitle: String { get }
}

public extension MKLoRaSwiftPeriodicModePageProtocol {

    var strategyDataList: [String] {
        ["BLE", "GPS", "BLE+GPS", "BLE*GPS", "BLE&GPS"]
    }

    var hideStrategy: Bool {
        false
    }

    var intervalPlaceholder: String {
        "30 ~ 86400"
    }

    var intervalUnit: String {
        "S"
    }

    var pageTitle: String {
        "Periodic Mode"
    }
}

//
//  MKLoRaSwiftMotionModePageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit

public protocol MKLoRaSwiftMotionModePageProtocol: MKLoRaSwiftDeviceModePageBaseProtocol {

    var fixOnStart: Bool { get set }

    var numberOfFixOnStart: String { get set }

    /// Positioning Strategy，索引对应 posStrategyDataList 中的可选项
    var posStrategyOnStart: Int { get set }

    var fixInTrip: Bool { get set }

    var reportIntervalInTrip: String { get set }

    /// Positioning Strategy，索引对应 posStrategyInTripDataList 中的可选项
    var posStrategyInTrip: Int { get set }

    var fixOnEnd: Bool { get set }

    var tripEndTimeout: String { get set }

    var numberOfFixOnEnd: String { get set }

    var reportIntervalOnEnd: String { get set }

    /// Positioning Strategy，索引对应 posStrategyDataList 中的可选项
    var posStrategyOnEnd: Int { get set }

    var fixOnStationary: Bool { get set }

    var reportIntervalOnStationary: String { get set }

    /// Positioning Strategy，索引对应 posStrategyDataList 中的可选项
    var posStrategyOnStationary: Int { get set }

    var notifyEventOnStart: Bool { get set }

    var notifyEventInTrip: Bool { get set }

    var notifyEventOnEnd: Bool { get set }

    // MARK: - Optional

    /// On Start / On End / On Stationary 的 Positioning Strategy 下拉列表，不实现时使用默认列表
    var posStrategyDataList: [String] { get }

    /// In Trip 的 Positioning Strategy 下拉列表，不实现时使用默认列表
    var posStrategyInTripDataList: [String] { get }

    /// 页面标题，不实现时使用默认值
    var pageTitle: String { get }

    /// 是否隐藏 "Number Of Fix On Start" 行，默认 false
    var hideFixCountOnStart: Bool { get }

    /// 是否隐藏 Stationary 相关配置，默认 false
    var hideStationary: Bool { get }

    /// 是否隐藏所有 Positioning Strategy 行，默认 false
    var hideStrategy: Bool { get }

    /// Number Of Fix On Start 占位提示，不实现时使用默认值
    var fixCountOnStartPlaceholder: String { get }

    /// Trip End Timeout 占位提示，不实现时使用默认值
    var tripEndTimeoutPlaceholder: String { get }

    /// Number Of Fix On End 占位提示，不实现时使用默认值
    var numberOfFixOnEndPlaceholder: String { get }

    /// 保存按钮图标，不实现使用基础组件默认图标
    func motionModePageSaveIcon() -> UIImage?

    /// 导航标题字体，不实现使用基础组件默认字体
    func motionModePageNavTitleFont() -> UIFont?
}

public extension MKLoRaSwiftMotionModePageProtocol {

    var posStrategyDataList: [String] {
        ["BLE", "GPS", "BLE+GPS", "BLE*GPS"]
    }

    var posStrategyInTripDataList: [String] {
        ["BLE", "GPS", "BLE+GPS", "BLE*GPS", "BLE&GPS"]
    }

    var pageTitle: String {
        "Motion Mode"
    }

    var hideFixCountOnStart: Bool {
        false
    }

    var hideStationary: Bool {
        false
    }

    var hideStrategy: Bool {
        false
    }

    var fixCountOnStartPlaceholder: String {
        "1~10"
    }

    var tripEndTimeoutPlaceholder: String {
        "1~180"
    }

    var numberOfFixOnEndPlaceholder: String {
        "1~10"
    }

    func motionModePageSaveIcon() -> UIImage? {
        nil
    }

    func motionModePageNavTitleFont() -> UIFont? {
        nil
    }
}

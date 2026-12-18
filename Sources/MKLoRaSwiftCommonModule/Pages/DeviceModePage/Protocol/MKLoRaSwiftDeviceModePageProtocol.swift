//
//  MKLoRaSwiftDeviceModePageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit

/// Device Mode 页协议。
/// 读/写接口继承自 MKLoRaSwiftDeviceModePageBaseProtocol：
/// OC 的 `readWithSucBlock:failedBlock:` 对应 `readData(sucBlock:failedBlock:)`，
/// OC 的 `configModeWithSucBlock:failedBlock:` 对应 `configData(sucBlock:failedBlock:)`。
public protocol MKLoRaSwiftDeviceModePageProtocol: MKLoRaSwiftDeviceModePageBaseProtocol {

    /// 当前设备模式索引，对应 deviceModeDataList
    var mode: Int { get set }

    // MARK: - Optional

    /// Device Mode 下拉列表，返回空数组时页面使用默认
    /// Standby Mode/Timing Mode/Periodic Mode/Motion Mode
    func deviceModeDataList() -> [String]

    /// 下级设置页入口标题，不实现则不显示入口分组
    func deviceModeSubPageTitles() -> [String]?

    /// 下级设置页控制器，顺序与 deviceModeSubPageTitles 一一对应
    func deviceModeSubPageViewControllers() -> [UIViewController]?

    /// 页面标题，不实现默认 Device Mode
    func deviceModePageTitle() -> String?
}

public extension MKLoRaSwiftDeviceModePageProtocol {

    func deviceModeDataList() -> [String] {
        []
    }

    func deviceModeSubPageTitles() -> [String]? { nil }

    func deviceModeSubPageViewControllers() -> [UIViewController]? { nil }

    func deviceModePageTitle() -> String? { nil }
}

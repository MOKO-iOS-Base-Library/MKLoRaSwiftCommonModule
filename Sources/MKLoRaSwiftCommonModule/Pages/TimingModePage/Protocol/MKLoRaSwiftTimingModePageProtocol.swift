//
//  MKLoRaSwiftTimingModePageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftTimingModePageProtocol: MKLoRaSwiftDeviceModePageBaseProtocol {

    /// 最大可以添加的时间点个数，默认 10
    var maxPointList: Int { get set }

    /// Positioning Strategy，索引对应 strategyDataList 中的可选项
    var strategy: Int { get set }

    var pointList: [MKLoRaSwiftTimingModeTimePointModel] { get set }

    /// 配置时间点
    func configData(pointList: [MKLoRaSwiftTimingModeTimePointModel],
                    sucBlock: @escaping () -> Void,
                    failedBlock: @escaping (NSError) -> Void)

    // MARK: - Optional

    /// Positioning Strategy 下拉列表，不实现时使用默认列表
    var strategyDataList: [String] { get }

    /// 是否隐藏 Positioning Strategy 行，默认 false
    var hideStrategy: Bool { get }

    /// 页面标题，不实现时使用默认值
    var pageTitle: String { get }

    /// 时间点分钟档位展示列表，默认 00~59；数组下标即 minuteGear
    var timePointMinuteGearList: [String]? { get }
}

public extension MKLoRaSwiftTimingModePageProtocol {

    var strategyDataList: [String] {
        ["BLE", "GPS", "BLE+GPS", "BLE*GPS", "BLE&GPS"]
    }

    var hideStrategy: Bool {
        false
    }

    var pageTitle: String {
        "Timing Mode"
    }

    var timePointMinuteGearList: [String]? {
        nil
    }

    /// 父协议要求的写接口，转发到带 pointList 的专门签名
    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        configData(pointList: pointList, sucBlock: sucBlock, failedBlock: failedBlock)
    }
}

//
//  MKLoRaSwiftTimeSegmentedPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftTimeSegmentedPageProtocol: MKLoRaSwiftDeviceModePageBaseProtocol {

    /// 最大可以添加的时间点个数，默认 3
    var maxPointList: Int { get set }

    /// Positioning Strategy，索引对应 strategyDataList 中的可选项
    var strategy: Int { get set }

    var pointList: [MKLoRaSwiftTimeSegmentedTimePeriodModel] { get set }

    /// 配置时间段
    func configData(pointList: [MKLoRaSwiftTimeSegmentedTimePeriodModel],
                    sucBlock: @escaping () -> Void,
                    failedBlock: @escaping (NSError) -> Void)

    // MARK: - Optional

    /// Positioning Strategy 下拉列表，不实现时使用默认列表
    var strategyDataList: [String] { get }

    /// 页面标题，不实现时使用默认值
    var pageTitle: String { get }

    /// 时间点的分钟档位展示列表，不实现时使用默认的 00~59
    func timePointMinuteGearList() -> [String]?
}

public extension MKLoRaSwiftTimeSegmentedPageProtocol {

    var strategyDataList: [String] {
        ["BLE", "GPS", "BLE+GPS", "BLE*GPS", "BLE&GPS"]
    }

    var pageTitle: String {
        "Time-Segmented Mode"
    }

    func timePointMinuteGearList() -> [String]? {
        nil
    }

    /// 父协议要求的写接口，转发到带 pointList 的专门签名
    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        configData(pointList: pointList, sucBlock: sucBlock, failedBlock: failedBlock)
    }
}

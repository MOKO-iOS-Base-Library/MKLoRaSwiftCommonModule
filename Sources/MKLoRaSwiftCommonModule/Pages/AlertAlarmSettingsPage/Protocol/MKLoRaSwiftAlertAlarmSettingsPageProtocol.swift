//
//  MKLoRaSwiftAlertAlarmSettingsPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftAlertAlarmSettingsPageProtocol: AnyObject {

    /// 0:Single Click  1:Double Click  2:Long Press 1s 3:Long Press 2s 4:Long Press 3s
    var mode: Int { get set }

    /// Positioning Strategy，索引对应 strategyDataList 中的可选项
    var strategy: Int { get set }

    var start: Bool { get set }

    var end: Bool { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// Positioning Strategy 下拉列表，不实现时使用默认列表
    var strategyDataList: [String]? { get }

    /// Trigger Mode 下拉列表，不实现时使用默认列表
    var triggerModeDataList: [String]? { get }
}

public extension MKLoRaSwiftAlertAlarmSettingsPageProtocol {

    var strategyDataList: [String]? { nil }

    var triggerModeDataList: [String]? { nil }
}

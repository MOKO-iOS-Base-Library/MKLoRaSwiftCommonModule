//
//  MKLoRaSwiftVibrationPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftVibrationPageProtocol: AnyObject {

    /// Shock Detection 开关
    var isOn: Bool { get set }

    /// Report Interval
    var reportInterval: String { get set }

    /// Shock Timeout
    var vibrationTimeout: String { get set }

    /// Shock Thresholds
    var vibrationThresholds: String { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// 是否隐藏 Shock Thresholds 输入项，默认 NO（显示）
    var hideShockThresholds: Bool { get }

    /// Shock 文本输入项的展示顺序，数组元素取值 0/1/2，分别对应
    /// Report Interval、Shock Timeout、Shock Thresholds；
    /// 不实现时按默认顺序展示
    var textFieldOrder: [Int]? { get }
}

public extension MKLoRaSwiftVibrationPageProtocol {

    var hideShockThresholds: Bool { false }

    var textFieldOrder: [Int]? { nil }
}

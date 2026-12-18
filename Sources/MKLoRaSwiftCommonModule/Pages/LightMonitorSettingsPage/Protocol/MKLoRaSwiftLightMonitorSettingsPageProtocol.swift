//
//  MKLoRaSwiftLightMonitorSettingsPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftLightMonitorSettingsPageProtocol: AnyObject {

    var isOn: Bool { get set }

    var sampleRate: String { get set }

    /// 当前光照强度，只读展示
    var intensity: String { get set }

    var alarmSwitch: Bool { get set }

    var lightThreshold: String { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// Sample Rate 输入范围提示，默认 "1~3600"
    var sampleRateRangeText: String? { get }

    /// Light Threshold 输入范围提示，默认 "10~200"
    var lightThresholdRangeText: String? { get }
}

public extension MKLoRaSwiftLightMonitorSettingsPageProtocol {

    var sampleRateRangeText: String? { nil }

    var lightThresholdRangeText: String? { nil }
}

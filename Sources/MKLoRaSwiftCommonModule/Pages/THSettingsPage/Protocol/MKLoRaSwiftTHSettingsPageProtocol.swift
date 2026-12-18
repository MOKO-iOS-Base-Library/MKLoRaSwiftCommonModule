//
//  MKLoRaSwiftTHSettingsPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftTHSettingsPageProtocol: AnyObject {

    var functionSwitch: Bool { get set }

    var sampleRate: String { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    // MARK: - 温湿度读数（部分设备支持）

    var hasTemperature: Bool { get }

    var temperature: String? { get }

    var hasHumidity: Bool { get }

    var humidity: String? { get }

    // MARK: - 文案

    /// 采样率输入框占位文案，默认“1~10”
    func thSettingsPageSampleRatePlaceholder() -> String

    /// 页面标题，默认“T&H Settings”
    func thSettingsPageTitle() -> String
}

public extension MKLoRaSwiftTHSettingsPageProtocol {

    var hasTemperature: Bool { false }

    var temperature: String? { nil }

    var hasHumidity: Bool { false }

    var humidity: String? { nil }

    func thSettingsPageSampleRatePlaceholder() -> String { "" }

    func thSettingsPageTitle() -> String { "" }
}

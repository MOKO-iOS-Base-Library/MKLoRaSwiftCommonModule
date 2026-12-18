//
//  MKLoRaSwiftAlarmPayloadSettingsPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit

public protocol MKLoRaSwiftAlarmPayloadSettingsPageProtocol: AnyObject {

    var isOn: Bool { get set }

    /// Duplicate Alarm Data Filter 0:No  1:MAC   2:MAC+Data Type 3:MAC+Raw Data
    var filter: Int { get set }

    var period: String { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// 保存按钮图标，不实现使用基础组件默认图标
    func alarmPayloadSettingsPageSaveIcon() -> UIImage?

    /// 导航标题字体，不实现使用基础组件默认字体
    func alarmPayloadSettingsPageNavTitleFont() -> UIFont?
}

public extension MKLoRaSwiftAlarmPayloadSettingsPageProtocol {

    func alarmPayloadSettingsPageSaveIcon() -> UIImage? { nil }

    func alarmPayloadSettingsPageNavTitleFont() -> UIFont? { nil }
}

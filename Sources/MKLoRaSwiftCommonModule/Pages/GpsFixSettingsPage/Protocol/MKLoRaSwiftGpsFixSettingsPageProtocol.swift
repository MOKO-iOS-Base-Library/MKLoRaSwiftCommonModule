//
//  MKLoRaSwiftGpsFixSettingsPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit

public protocol MKLoRaSwiftGpsFixSettingsPageProtocol: AnyObject {

    /*
     0：No Report
     1：Periodic Report
     2：Timing Report
     3：Motion Report
     4：Report with BLE Payload
     */
    var strategy: Int { get set }

    /// Positioning Timeout，单位 s
    var timeout: String { get set }

    /// PDOP，单位 x0.1
    var pdop: String { get set }

    /// GPS Extreme Mode
    var gpsExtremeMode: Bool { get set }

    /// 读取
    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// 配置
    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    // MARK: - Optional

    /// GPS Fix Strategy 选项文案，不实现默认 No Report/Periodic Report/Timing Report/Motion Report/Report with BLE Payload
    func gpsFixSettingsPageStrategyList() -> [String]

    /// Report Settings 子页面，顺序对应 Periodic/Timing/Motion Report Settings
    func gpsFixSettingsPageReportViewControllers() -> [UIViewController]?

    /// 保存按钮图标，不实现使用基础组件默认图标
    func gpsFixSettingsPageSaveIcon() -> UIImage?

    /// 导航标题字体，不实现使用基础组件默认字体
    func gpsFixSettingsPageNavTitleFont() -> UIFont?
}

public extension MKLoRaSwiftGpsFixSettingsPageProtocol {

    func gpsFixSettingsPageStrategyList() -> [String] { [] }

    func gpsFixSettingsPageReportViewControllers() -> [UIViewController]? { nil }

    func gpsFixSettingsPageSaveIcon() -> UIImage? { nil }

    func gpsFixSettingsPageNavTitleFont() -> UIFont? { nil }
}

//
//  MKLoRaSwiftAboutPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit

public protocol MKLoRaSwiftAboutPageProtocol: AnyObject {

    /// 应用名称（如 "MT001"、"LW003 Plus"）
    var appName: String { get }

    /// App 版本（如 "APP Version:1.0.6"），由各产品模块手动传入
    var appVersionLabel: String { get }

    /// 固件版本（如 "FW Version:V1.0"、"FW Version:1.0"）
    var firmwareLabel: String { get }

    /// App 图标，不实现时不显示图标
    var aboutIcon: UIImage? { get }

    /// 底部图标，不实现时不显示图标
    var bottomIcon: UIImage? { get }
}

public extension MKLoRaSwiftAboutPageProtocol {

    var aboutIcon: UIImage? { nil }

    var bottomIcon: UIImage? { nil }
}

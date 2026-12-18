//
//  MKLoRaSwiftBleSettingsPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit

public protocol MKLoRaSwiftBleSettingsPageProtocol: AnyObject {

    /// ADV Name
    var advName: String { get set }

    /// Tx Power 数值索引（各模块档位不同，基础库只存数值）
    var txPower: Int { get set }

    /// ADV Interval
    var interval: String { get set }

    /// Beacon Mode（仅 AJ/ST 等 6 字段档模块有）
    var beaconMode: Bool { get set }

    /// Broadcast Timeout
    var timeout: String { get set }

    /// Login Password 开关
    var needPassword: Bool { get set }

    /// 读取
    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// 配置
    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    // MARK: - Optional

    /// 是否通过密码登录（决定 Change Password 入口是否可点击），默认 true
    var hasLoginPassword: Bool { get }

    /// Change Password 入口点击（业务侧处理 alert + SDK 调用）
    func bleSettingsPageDidSelectChangePassword()

    /// 各档位Tx Power的dBm文案，顺序与设备数值索引一致，默认 ["0dBm"]
    func bleSettingsPageTxPowerValues() -> [String]

    /// ADV Name 最大输入长度，默认 16（AF/AI 为 20）
    var bleSettingsPageAdvNameMaxLength: Int { get }

    /// Beacon Mode 开启时是否仍显示 Broadcast Timeout，默认 false（Beacon Mode 下隐藏）
    var bleSettingsPageAlwaysShowBroadcastTimeout: Bool { get }

    /// 页面标题，默认 Bluetooth Settings
    func bleSettingsPageTitle() -> String?

    /// 保存按钮图标，不实现使用基础组件默认图标
    func bleSettingsPageSaveIcon() -> UIImage?

    /// 导航标题字体，不实现使用基础组件默认字体
    func bleSettingsPageNavTitleFont() -> UIFont?

    /// ADV Interval 最大输入长度，默认 3
    var bleSettingsPageAdvIntervalMaxLength: Int { get }

    /// ADV Interval 提示文案，默认 1 ~ 100
    func bleSettingsPageAdvIntervalPlaceholder() -> String?

    /// Tx Power 行高，默认 95.f（9/14 档位模块原设计 85.f，28 档位密集模块 95.f）
    func bleSettingsPageTxPowerRowHeight() -> CGFloat

    /// Tx Power 行括号内说明文字，不实现由基础库根据 bleSettingsPageTxPowerValues 动态生成
    func bleSettingsPageTxPowerNoteText() -> String?

    /// 页面底部额外间距，用于避开 TabBar，默认 0
    func bleSettingsPageBottomInset() -> CGFloat

    /// 是否隐藏 Beacon Mode 分组（模块不支持 Beacon Mode 时返回 true），默认 false
    var bleSettingsPageHideBeaconMode: Bool { get }
}

public extension MKLoRaSwiftBleSettingsPageProtocol {

    var hasLoginPassword: Bool { true }

    func bleSettingsPageDidSelectChangePassword() {}

    func bleSettingsPageTxPowerValues() -> [String] { ["0dBm"] }

    var bleSettingsPageAdvNameMaxLength: Int { 16 }

    var bleSettingsPageAlwaysShowBroadcastTimeout: Bool { false }

    func bleSettingsPageTitle() -> String? { nil }

    func bleSettingsPageSaveIcon() -> UIImage? { nil }

    func bleSettingsPageNavTitleFont() -> UIFont? { nil }

    var bleSettingsPageAdvIntervalMaxLength: Int { 3 }

    func bleSettingsPageAdvIntervalPlaceholder() -> String? { nil }

    func bleSettingsPageTxPowerRowHeight() -> CGFloat { 95 }

    func bleSettingsPageTxPowerNoteText() -> String? { nil }

    func bleSettingsPageBottomInset() -> CGFloat { 0 }

    var bleSettingsPageHideBeaconMode: Bool { false }
}

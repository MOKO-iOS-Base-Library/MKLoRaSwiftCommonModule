//
//  MKLoRaSwiftFullSettingPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit

public protocol MKLoRaSwiftFullSettingPageProtocol: MKLoRaSwiftSettingPageProtocol {

    var supportClassType: Bool { get }

    var supportMessageType: Bool { get }

    var supportServerPlatform: Bool { get }

    var supportMaxRetransmissionTimes: Bool { get }

    var supportADRACK: Bool { get }

    /// 0:非确认帧，1:确认帧
    var messageType: Int { get set }

    /// 0:classA，1:classC
    var classType: Int { get set }

    // MARK: - Optional

    /// 0:Third Party NS，1:MOKO IoT DM
    var platform: Int? { get set }

    /// Gateway ID
    var gatewayEUI: String? { get set }

    /// 1/2，页面使用从0开始的数据索引
    var transmissions: Int? { get set }

    /// 0~3
    var retransmission: Int? { get set }

    var mokoDevEUI: String { get }

    var account: String { get }

    var isLoggedIn: Bool { get }

    func currentRegion() -> Int

    func regionList() -> [String]

    /// 当前未登录时，业务弹出登录流程（带环境切换）
    func showLogin(from viewController: UIViewController, completion: @escaping () -> Void)

    func showLogout(from viewController: UIViewController, completion: @escaping () -> Void)

    func addDeviceToCloud(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// 是否显示 Transmissions，默认显示
    var supportTransmissions: Bool { get }

    /// 是否使用独立型设置页布局，默认使用全功能设置页布局
    var supportStandaloneSetting: Bool { get }

    /// 独立型设置页单值 DR
    var DR: Int? { get set }

    /// 独立型设置页 UplinkDellTime，0/1
    var dellTime: Int? { get set }

    /// 独立型设置页 CH 索引，默认按照 CH 值在列表中查找
    func standaloneCHLIndex() -> Int

    func standaloneCHHIndex() -> Int

    /// 确认帧最大重传次数选项，默认 0~3
    func retransmissionValueList() -> [String]

    /// 高级设置说明文案，默认使用全功能设置页文案
    func CHNoteMsg() -> String

    func dutyCycleNoteMsg() -> String

    func DRForJoinNoteMsg() -> String

    /// ADR ACK 输入框占位文案，默认 1-255
    func ACKLimitPlaceholder() -> String

    func ACKDelayPlaceholder() -> String

    /// 当前设备是否支持 EU868 单通道，页面仅在 EU868 Region 下显示
    var supportEU868SingleChannel: Bool { get }

    var eu868SignleChannelStatus: Bool? { get set }

    /// 0: 868.1MHz 1:868.3MHz 2:868.5MHz
    var eu868SignleChannel: Int? { get set }
}

public extension MKLoRaSwiftFullSettingPageProtocol {

    var platform: Int? {
        get { nil }
        set {}
    }

    var gatewayEUI: String? {
        get { nil }
        set {}
    }

    var transmissions: Int? {
        get { nil }
        set {}
    }

    var retransmission: Int? {
        get { nil }
        set {}
    }

    var mokoDevEUI: String { "" }

    var account: String { "" }

    var isLoggedIn: Bool { false }

    func showLogin(from viewController: UIViewController, completion: @escaping () -> Void) {}

    func showLogout(from viewController: UIViewController, completion: @escaping () -> Void) {
        completion()
    }

    func addDeviceToCloud(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        failedBlock(NSError(domain: "MKLoRaSwiftCommonModule", code: -1, userInfo: nil))
    }

    var supportTransmissions: Bool { true }

    var supportStandaloneSetting: Bool { false }

    var DR: Int? {
        get { nil }
        set {}
    }

    var dellTime: Int? {
        get { nil }
        set {}
    }

    func standaloneCHLIndex() -> Int {
        let valueList = CHLValueList()
        var index = 0
        for (i, value) in valueList.enumerated() where Int(value) == CHL {
            index = i
            break
        }
        return index
    }

    func standaloneCHHIndex() -> Int {
        let valueList = CHHValueList()
        var index = 0
        for (i, value) in valueList.enumerated() where Int(value) == CHH {
            index = i
            break
        }
        return index
    }

    func retransmissionValueList() -> [String] {
        ["0", "1", "2", "3"]
    }

    func CHNoteMsg() -> String {
        "*It is only used for US915,AU915,CN470"
    }

    func dutyCycleNoteMsg() -> String {
        "*It is only used for EU868,CN779, EU433,and RU864. Off: The uplink report interval will not be limit by region freqency. On:The uplink report interval will be limit by region freqency."
    }

    func DRForJoinNoteMsg() -> String {
        "*It is only used for CN470, CN779, EU433, EU868,KR920, IN865, RU864."
    }

    func ACKLimitPlaceholder() -> String {
        "1-255"
    }

    func ACKDelayPlaceholder() -> String {
        "1-255"
    }

    var supportEU868SingleChannel: Bool { false }

    var eu868SignleChannelStatus: Bool? {
        get { nil }
        set {}
    }

    var eu868SignleChannel: Int? {
        get { nil }
        set {}
    }
}

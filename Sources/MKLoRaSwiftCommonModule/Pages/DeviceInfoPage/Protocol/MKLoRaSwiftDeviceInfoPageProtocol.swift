//
//  MKLoRaSwiftDeviceInfoPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit

public protocol MKLoRaSwiftDeviceInfoPageProtocol: AnyObject {

    /// 软件版本（所有模块都有）
    var software: String { get set }

    /// 固件版本（所有模块都有）
    var firmware: String { get set }

    /// 硬件版本（所有模块都有）
    var hardware: String { get set }

    /// 电池电压/电量（所有模块都有，部分模块字段名为 battery）
    var voltage: String { get set }

    /// MAC 地址（所有模块都有）
    var macAddress: String { get set }

    /// 产品型号（所有模块都有）
    var productMode: String { get set }

    /// 厂商信息（所有模块都有）
    var manu: String { get set }

    /// 读取设备信息
    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    // MARK: - Optional

    /// 电池电压显示文本（含单位）。不实现则默认 voltage + "mV"。
    /// 例如 AF 返回 "\(voltage) V"。
    func deviceInfoPageVoltageDisplayText() -> String?

    /// ICCID（仅 MKCellular 等 Cellular 模块有）
    var iccid: String? { get }

    /// IMEI（仅 MKCellular 等 Cellular 模块有）
    var imei: String? { get }

    /// 固件版本行点击（业务可以 push DFU 页面；返回 true 表示业务处理了）
    func deviceInfoPageShouldHandleFirmwareTap() -> Bool

    /// Battery Consumption Information 入口点击
    func deviceInfoPageDidSelectBatteryConsumption()

    /// Debugger Mode 入口点击
    func deviceInfoPageDidSelectDebugger(withMacAddress macAddress: String)

    /// 三击手势（Selftest）
    func deviceInfoPageDidTripleTap()

    /// 是否需要监听 DFU 开始通知
    func deviceInfoPageShouldObserveDFUNotification() -> Bool

    /// DFU 开始通知名，与 UpdatePage 的 mk_lora_update_startDfuNotificationName 对应。
    /// 不实现则使用默认通知名 mk_loraModule_deviceInfo_startDfuProcessNotification。
    func deviceInfoPageStartDfuNotificationName() -> String?

    /// 是否显示 Decoder Export 行（位于 Debugger Mode 下方），默认 false
    var supportDecoderExport: Bool { get }

    /// Decoder Export 行点击，业务自行处理导出逻辑
    func deviceInfoPageDidSelectDecoderExport()
}

public extension MKLoRaSwiftDeviceInfoPageProtocol {

    func deviceInfoPageVoltageDisplayText() -> String? { nil }

    var iccid: String? { nil }

    var imei: String? { nil }

    func deviceInfoPageShouldHandleFirmwareTap() -> Bool { false }

    func deviceInfoPageDidSelectBatteryConsumption() {}

    func deviceInfoPageDidSelectDebugger(withMacAddress macAddress: String) {}

    func deviceInfoPageDidTripleTap() {}

    func deviceInfoPageShouldObserveDFUNotification() -> Bool { false }

    func deviceInfoPageStartDfuNotificationName() -> String? { nil }

    var supportDecoderExport: Bool { false }

    func deviceInfoPageDidSelectDecoderExport() {}
}

//
//  MKLoRaSwiftUpdatePageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation
import CoreBluetooth

/// OTA 升级页面数据协议，各模块提供设备信息即可
public protocol MKLoRaSwiftUpdatePageProtocol: AnyObject {

    /// 是否使用 MKDFUWapper 进行升级，返回 false 使用 NordicDFU
    func mk_lora_update_useDFUWapper() -> Bool

    /// 当前连接的设备
    func mk_lora_update_peripheral() -> CBPeripheral?

    /// 使用 MKDFUWapper 升级前断开 App 的 BLE 连接
    func mk_lora_update_disconnect()

    /// NordicDFU 升级到上传阶段时释放中央管理器
    func mk_lora_update_centralManagerDealloc()

    /// DFU 开始前的通知名，不实现则不发送通知
    func mk_lora_update_startDfuNotificationName() -> String?

    /// DFU 状态变化通知名，userInfo 中的 isUpdating 标识当前是否正在升级
    func mk_lora_update_dfuStateChangedNotificationName() -> String?

    /// 升级结束后的清理，例如释放中央管理器、发送模块通知
    func mk_lora_update_cleanUpAfterUpdate()
}

public extension MKLoRaSwiftUpdatePageProtocol {

    func mk_lora_update_disconnect() {}

    func mk_lora_update_centralManagerDealloc() {}

    func mk_lora_update_startDfuNotificationName() -> String? { nil }

    func mk_lora_update_dfuStateChangedNotificationName() -> String? { nil }

    func mk_lora_update_cleanUpAfterUpdate() {}
}

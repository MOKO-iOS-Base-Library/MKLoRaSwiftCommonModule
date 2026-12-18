//
//  MKLoRaSwiftDebuggerPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftDebuggerPageProtocol: AnyObject {

    /// 设备 MAC 地址（日志的唯一标识）
    var macAddress: String { get }

    /// 当前设备是否已连接
    var isDeviceConnected: Bool { get }

    /// 从本地读取日志数据
    func fetchLogData(sucBlock: @escaping ([[String: Any]]) -> Void, failedBlock: @escaping (NSError) -> Void)

    /// 删除所有日志（按 macAddress 维度）
    func deleteAllLogs(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// 将日志列表保存到本地
    func insertLogDatas(_ logList: [[String: Any]], macAddress: String, sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// 开始 Debugger 模式，持续通过 logBlock 回调推送日志
    func startDebuggerMode(logBlock: @escaping (String) -> Void)

    /// 停止 Debugger 模式
    func stopDebuggerMode()

    // MARK: - Optional

    /// 当前固件版本标签（可选）
    func currentFirmwareLabel() -> String?

    /// 进入 Debugger 模式时需要发送的模块通知名（可选，用于 TabBar 等）
    func debuggerModeStartNotificationName() -> String?

    /// 退出 Debugger 模式时需要发送的模块通知名（可选）
    func debuggerModeStopNotificationName() -> String?

    /// 设备断开连接时需要发送的返回根页面通知名（可选）
    func popToRootViewControllerNotificationName() -> String?

    /// 模块自身的设备连接状态改变通知名（可选）
    func peripheralConnectStateChangedNotificationName() -> String?
}

public extension MKLoRaSwiftDebuggerPageProtocol {

    func currentFirmwareLabel() -> String? { nil }

    func debuggerModeStartNotificationName() -> String? { nil }

    func debuggerModeStopNotificationName() -> String? { nil }

    func popToRootViewControllerNotificationName() -> String? { nil }

    func peripheralConnectStateChangedNotificationName() -> String? { nil }
}

//
//  MKLoRaSwiftSynDataPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit

/// 本地数据同步页面图标类型
public enum MKLoRaSwiftSynDataPageIconType: Int {
    case syncEnable
    case syncDisable
    case deleteEnable
    case deleteDisable
    case exportEnable
    case exportDisable
}

/// 本地数据同步页面业务协议。
/// 各产品模块通过实现本协议完成设备通信、数据解析与本地缓存，
/// 公共控制器负责页面交互与展示。
public protocol MKLoRaSwiftSynDataPageProtocol: AnyObject {

    // MARK: - 设备通信

    /// 读取设备指定天数的存储数据
    func readNumberOfDaysStoredData(days: Int,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (NSError) -> Void)

    /// 暂停/继续发送本地存储数据
    func pauseSendLocalData(_ pause: Bool,
                            sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (NSError) -> Void)

    /// 清除设备上的所有存储数据
    func clearAllDatas(sucBlock: @escaping () -> Void,
                       failedBlock: @escaping (NSError) -> Void)

    /// 开始监听设备发送的存储数据，通过 handler 回调原始数据帧
    func startReceiveStorageData(handler: @escaping (String) -> Void)

    /// 停止监听设备发送的存储数据
    func stopReceiveStorageData()

    /// 定时通信，防止设备因长时间无通信断开连接
    func keepAlive()

    // MARK: - 数据解析

    /// 解析汇总数据帧。
    /// 返回 ["dataNumber": NSNumber, "totalSum": String]
    /// dataNumber 为当前帧携带的数据条数，为 0 时表示最后一帧；
    /// totalSum 为设备端存储的总条数。
    func parseSynDataSummary(_ content: String) -> [String: Any]

    /// 解析一帧数据，返回统一的展示行模型。
    /// 时间字段使用以下任意一种：
    ///   1. "date": String（完整时间字符串）
    ///   2. "dateDic": [String: Any]（year/month/day/hour/minute/second）
    ///   3. "timestamp": String + "timezone": String（时区索引，对应 UTC-12:00 ~ UTC+14:00）
    /// 其余字段："rawData"（必填）、"macAddress"、"rssi"、"deviceType"
    func parseSynDataContent(_ content: String) -> [[String: Any]]

    // MARK: - 本地缓存（可选）

    /// 读取本地缓存数据，不实现则视为无本地缓存
    func readLocalData(sucBlock: @escaping ([[String: Any]]) -> Void,
                       failedBlock: @escaping (NSError) -> Void)

    /// 清除本地缓存，不实现则视为无本地缓存
    @discardableResult
    func clearLocalData() -> Bool

    /// 保存数据到本地缓存，不实现则视为无本地缓存
    func saveLocalDataList(_ dataList: [[String: Any]],
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void)

    /// 页面图标，不实现则不显示图标
    func synDataPageIcon(type: MKLoRaSwiftSynDataPageIconType) -> UIImage?

    // MARK: - 页面配置

    /// 页面标题，不实现时使用默认值 "Local Data Sync"
    var synDataPageTitle: String { get }

    /// 导出文件名，不实现时使用默认值 "LoRaWAN Data.txt"
    var synDataPageExportFileName: String { get }

    /// "Time" 输入框缓存 key，不实现则不缓存
    var synDataPageDaysKey: String { get }

    /// 存储总条数缓存 key，不实现则不缓存
    var synDataPageTotalSumKey: String { get }

    /// 是否展示 MAC Address，默认 NO
    var synDataPageShowMacAddress: Bool { get }

    /// 是否展示 RSSI，默认 NO
    var synDataPageShowRSSI: Bool { get }

    /// 是否展示 Device Type，默认 NO
    var synDataPageShowDeviceType: Bool { get }

    /// 导出时是否包含 MAC/RSSI，默认 NO
    var synDataPageExportDetail: Bool { get }

    /// 点击返回时是否先暂停设备发送并缓存数据，默认 YES
    var synDataPagePauseOnBack: Bool { get }

    /// MAC 展示前缀，不实现时使用默认值 "MAC Address:"
    var synDataPageMacTitle: String { get }
}

public extension MKLoRaSwiftSynDataPageProtocol {

    func readLocalData(sucBlock: @escaping ([[String: Any]]) -> Void,
                       failedBlock: @escaping (NSError) -> Void) {
        sucBlock([])
    }

    @discardableResult
    func clearLocalData() -> Bool {
        false
    }

    func saveLocalDataList(_ dataList: [[String: Any]],
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        sucBlock()
    }

    func synDataPageIcon(type: MKLoRaSwiftSynDataPageIconType) -> UIImage? {
        nil
    }

    var synDataPageTitle: String { "" }

    var synDataPageExportFileName: String { "" }

    var synDataPageDaysKey: String { "" }

    var synDataPageTotalSumKey: String { "" }

    var synDataPageShowMacAddress: Bool { false }

    var synDataPageShowRSSI: Bool { false }

    var synDataPageShowDeviceType: Bool { false }

    var synDataPageExportDetail: Bool { false }

    var synDataPagePauseOnBack: Bool { true }

    var synDataPageMacTitle: String { "" }
}

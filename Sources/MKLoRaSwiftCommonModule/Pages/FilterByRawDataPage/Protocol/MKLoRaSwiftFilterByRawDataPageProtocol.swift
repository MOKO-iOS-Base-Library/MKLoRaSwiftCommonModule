//
//  MKLoRaSwiftFilterByRawDataPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import UIKit

/// 定义每个 section 里可以显示哪些 BLE Raw Data 类型
public enum MKLoRaSwiftFilterByRawDataType: Int {
    case iBeacon
    case eddystoneUID
    case eddystoneURL
    case eddystoneTLM
    case bxpBeacon
    case bxpDeviceInfo
    case bxpAcc
    case bxpTH
    case bxpButton
    case bxpTag
    case pir
    case tof
    case nanoBeacon
    case other
}

public protocol MKLoRaSwiftFilterByRawDataPageProtocol: AnyObject {

    /// 导航栏标题（defaultTitle）
    var pageTitle: String? { get set }

    // MARK: - section0: iBeacon + Eddystone + BXP-iBeacon（开关状态，右侧显示 ON/OFF）

    var iBeacon: Bool { get set }
    var uid: Bool { get set }
    var url: Bool { get set }
    var tlm: Bool { get set }
    var bxpBeacon: Bool { get set }

    // MARK: - section1: BXP 三个开关（行内直接切换）

    var bxpDeviceInfo: Bool { get set }
    var bxpAcc: Bool { get set }
    var bxpTH: Bool { get set }

    // MARK: - section2: 原始数据类型列表（开关状态 + 点击 push 子 Controller）

    var bxpButton: Bool { get set }
    var bxpTag: Bool { get set }
    var pir: Bool { get set }
    var tof: Bool { get set }
    var nanoBeacon: Bool { get set }
    var other: Bool { get set }

    // MARK: - 必须由业务模块实现的方法

    /// 告诉 Controller section2 应该显示哪些类型
    /// 业务模块决定哪些类型在硬件上受支持。返回值里的 rawType 决定行顺序。
    /// 示例：AJ 返回 [.pir, .tof, .nanoBeacon, .other]；PB 返回 [.pir, .other]
    func supportedRawDataTypesForSection2() -> [MKLoRaSwiftFilterByRawDataType]

    /// section2 点击后 push 哪个子 Controller
    /// rawType 指明用户点了哪种类型
    func pushFilterController(forRawType rawType: MKLoRaSwiftFilterByRawDataType,
                              navController: UINavigationController?)

    /// section1 开关变化回调（三个 BXP 开关）
    /// isOn: 新值
    /// sucBlock: 写设备成功后 reload 对应 cell
    /// failedBlock: 写设备失败
    func configBXPDeviceInfoStatus(_ isOn: Bool,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (NSError) -> Void)

    func configBXPAccStatus(_ isOn: Bool,
                            sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (NSError) -> Void)

    func configBXPTHStatus(_ isOn: Bool,
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void)

    /// 读设备状态 → 更新所有开关状态
    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
}

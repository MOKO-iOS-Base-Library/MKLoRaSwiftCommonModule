//
//  MKLoRaSwiftManDownPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftManDownPageProtocol: AnyObject {

    /// Man Down / Idle Detection 开关（所有模块都有，部分模块字段名 detection）
    var isOn: Bool { get set }

    /// Idle Detection Timeout（所有模块都有；AJ/AK/ST 叫 interval，Cellular/WB 叫 timeout，基础库统一叫 interval）
    var interval: String { get set }

    /// 读取
    func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// 配置
    func config(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// Reset Idle Status
    func resetIdleStatus(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    // MARK: - Cellular/WB 专属字段

    /// 上报间隔（仅 Cellular/WB 有）
    var reportInterval: String? { get set }
    /// 开始时间（仅 Cellular/WB 有）
    var start: Bool { get set }
    /// 结束时间（仅 Cellular/WB 有）
    var end: Bool { get set }
}

public extension MKLoRaSwiftManDownPageProtocol {

    var reportInterval: String? {
        get { nil }
        set {}
    }

    var start: Bool {
        get { false }
        set {}
    }

    var end: Bool {
        get { false }
        set {}
    }
}

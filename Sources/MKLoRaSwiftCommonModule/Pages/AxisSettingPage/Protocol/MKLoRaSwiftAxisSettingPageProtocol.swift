//
//  MKLoRaSwiftAxisSettingPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftAxisSettingPageProtocol: AnyObject {

    /// Motion Wakeup Threshold
    var wakeupThreshold: String { get set }
    /// Motion Wakeup Duration
    var wakeupDuration: String { get set }
    /// Motion Threshold
    var motionThreshold: String { get set }
    /// Motion Duration
    var motionDuration: String { get set }

    /// 读取
    func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
    /// 配置
    func config(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// 3-Axis Sensor Switch（仅 AJ/AK/ST 等模块有，Cellular/WB/AF/AI/DL 等没有），
    /// 返回 nil 表示当前模块没有该开关
    var isOn: Bool? { get set }
}

public extension MKLoRaSwiftAxisSettingPageProtocol {

    var isOn: Bool? {
        get { nil }
        set {}
    }
}

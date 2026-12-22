//
//  MKLoRaSwiftBleFixPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import UIKit

/// 对应 OC `MKFilterBleFixProtocol`
public protocol MKLoRaSwiftBleFixPageProtocol: AnyObject {

    // MARK: - 基础配置（@required）

    /// 导航栏标题（defaultTitle），一般是 "Bluetooth Fix"
    var pageTitle: String? { get set }

    // MARK: - section0：TextFieldCell（2 个，必填）

    /// Positioning Timeout：1~10，单位秒
    var timeout: String { get set }

    /// Number Of MAC：1~15
    var number: String { get set }

    func timeoutTextFieldValueChanged(_ value: String)

    func numberOfMACTextFieldValueChanged(_ value: String)

    // MARK: - section2：NormalSliderCell（1 个，必填）

    /// -127~0
    var rssi: Int { get set }

    func rssiSliderValueChanged(_ value: Int)

    // MARK: - section3：FilterRelationshipCell（1 个，必填）

    var relationship: Int { get set }

    func relationshipDataList() -> [String]

    func relationshipChanged(_ dataListIndex: Int)

    // MARK: - section4：SettingTextCell（3 个）

    func bleFixPagePushFilterByMac(from controller: UIViewController)

    func bleFixPagePushFilterByRawData(from controller: UIViewController)

    // MARK: - 可选成员（对应 OC 的 @optional，必须有声明才能动态派发）

    /// Bluetooth Fix Mechanism，-1 表示设备不支持
    var priority: Int { get set }

    func priorityDataList() -> [String]

    func priorityChanged(_ dataListIndex: Int)

    /// Scanning Type/PHY，-1 表示设备不支持
    var phy: Int { get set }

    func phyDataList() -> [String]

    func phyChanged(_ dataListIndex: Int)

    func bleFixPagePushFilterByAdvName(from controller: UIViewController)

    func hasPayloadContentsSection() -> Bool

    func payloadContentsTitle() -> String?

    func bleFixPagePushPayloadContents(from controller: UIViewController)

    // MARK: - 核心（必填）

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
}

// MARK: - @optional 默认实现（对应 OC 的 @optional）

public extension MKLoRaSwiftBleFixPageProtocol {

    // MARK: - Bluetooth Fix Mechanism
    /// 硬件不支持时不返回数据（priorityDataList 为空），整行隐藏
    var priority: Int {
        get { 0 }
        set {}
    }

    func priorityDataList() -> [String] { [] }

    func priorityChanged(_ dataListIndex: Int) {}

    // MARK: - PHY
    /// 硬件不支持 PHY 时 phyDataList 为空，section1 只显示 Mechanism 一行；两者都为空则整段隐藏
    var phy: Int {
        get { 0 }
        set {}
    }

    func phyDataList() -> [String] { [] }

    func phyChanged(_ dataListIndex: Int) {}

    // MARK: - ADV Name 过滤
    /// 部分硬件不支持，不实现则点击时不 push
    func bleFixPagePushFilterByAdvName(from controller: UIViewController) {}

    // MARK: - Payload Contents section
    /// 整个 section 可选
    func hasPayloadContentsSection() -> Bool { false }

    func payloadContentsTitle() -> String? { nil }

    func bleFixPagePushPayloadContents(from controller: UIViewController) {}
}

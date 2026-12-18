//
//  MKLoRaSwiftOtherTypeContentPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

/// 数据块过滤选项 Model（Protocol 层暴露，供 Controller 使用）
public protocol MKLoRaSwiftOtherBlockOptionModelProtocol: AnyObject {

    var dataType: String { get set }

    var minIndex: Int { get set }

    var maxIndex: Int { get set }

    func validParams() -> Bool
}

public protocol MKLoRaSwiftOtherTypeContentPageProtocol: AnyObject {

    var blockList: [[String: Any]] { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configBlockOptionList(_ list: [[String: Any]],
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (NSError) -> Void)

    // MARK: - 扩展字段（部分设备支持）

    func contentPageShowExtendedFields() -> Bool

    var macAddress: Bool { get set }

    var rssi: Bool { get set }

    var timestamp: Bool { get set }

    var advertising: Bool { get set }

    var response: Bool { get set }
}

public extension MKLoRaSwiftOtherTypeContentPageProtocol {

    func contentPageShowExtendedFields() -> Bool { false }

    var macAddress: Bool {
        get { false }
        set {}
    }

    var rssi: Bool {
        get { false }
        set {}
    }

    var timestamp: Bool {
        get { false }
        set {}
    }

    var advertising: Bool {
        get { false }
        set {}
    }

    var response: Bool {
        get { false }
        set {}
    }
}

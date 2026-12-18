//
//  MKLoRaSwiftApplicationPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit

public protocol MKLoRaSwiftApplicationPageProtocol: AnyObject {

    /// Time Sync Interval
    var timeSyncInterval: String { get set }

    /// Network Interval
    var checkInterval: String { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    // MARK: - Optional

    /// 是否隐藏 Message Type Settings 行，默认 false
    var hideMessageType: Bool { get }

    /// Network Interval 行的标题，不实现时使用默认值
    var checkIntervalTitle: String { get }

    /// Network Interval 行的占位提示，不实现时使用默认值
    var checkIntervalPlaceholder: String { get }

    /// Network Interval 行的单位，不实现时使用默认值
    var checkIntervalUnit: String { get }

    /// Message Type Settings 行点击后的跳转，不实现时不做处理
    func pushToMessageTypePage(from controller: UIViewController)

    /// 是否显示 Multicase Group 行，默认 false，为 true 时显示在 Message Type Settings 上方
    var showMulticaseGroup: Bool { get }

    /// Multicase Group 行的标题，不实现时使用默认值
    var multicaseGroupTitle: String { get }

    /// Multicase Group 行点击后的跳转，不实现时不做处理
    func pushToMulticaseGroupPage(from controller: UIViewController)
}

public extension MKLoRaSwiftApplicationPageProtocol {

    var hideMessageType: Bool { false }

    var checkIntervalTitle: String { "Network Interval" }

    var checkIntervalPlaceholder: String { "0~255" }

    var checkIntervalUnit: String { "H" }

    func pushToMessageTypePage(from controller: UIViewController) {}

    var showMulticaseGroup: Bool { false }

    var multicaseGroupTitle: String { "Multicase Group" }

    func pushToMulticaseGroupPage(from controller: UIViewController) {}
}

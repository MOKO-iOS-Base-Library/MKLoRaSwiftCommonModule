//
//  MKLoRaSwiftPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit

public protocol MKLoRaSwiftPageProtocol: AnyObject {

    var modem: String { get set }

    var region: String { get set }

    var classType: String { get set }

    /// 网络连接状态
    var networkStatus: String { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    // MARK: - Optional

    /// 子组件实现：点击 Connection Settings 时的跳转，返回 true 表示业务已处理
    func loraPagePushToLoRaSetting(from controller: UIViewController) -> Bool

    /// 子组件实现：点击 Application Settings 时的跳转，返回 true 表示业务已处理
    func loraPagePushToLoRaApplication(from controller: UIViewController) -> Bool

    /// 子组件实现左上角返回按钮行为，返回 true 表示已处理
    func loraPageHandleLeftButtonTap(from controller: UIViewController) -> Bool
}

public extension MKLoRaSwiftPageProtocol {

    func loraPagePushToLoRaSetting(from controller: UIViewController) -> Bool { false }

    func loraPagePushToLoRaApplication(from controller: UIViewController) -> Bool { false }

    func loraPageHandleLeftButtonTap(from controller: UIViewController) -> Bool { false }
}

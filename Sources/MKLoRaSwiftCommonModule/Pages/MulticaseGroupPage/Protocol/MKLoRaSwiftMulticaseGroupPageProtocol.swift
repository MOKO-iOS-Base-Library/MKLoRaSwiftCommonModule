//
//  MKLoRaSwiftMulticaseGroupPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit

public protocol MKLoRaSwiftMulticaseGroupPageProtocol: AnyObject {

    var isOn: Bool { get set }

    var mcAddr: String { get set }

    var mcAppSkey: String { get set }

    var mcNwkSkey: String { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    // MARK: - Optional

    /// 页面标题，同时作为开关行文案，不实现默认 Multicase Group
    func multicaseGroupPageTitle() -> String?

    /// 开关行文案字体，不实现使用默认字体
    func multicaseGroupPageSwitchMsgFont() -> UIFont?

    /// 开关行文案颜色，不实现使用默认颜色
    func multicaseGroupPageSwitchMsgColor() -> UIColor?

    /// 保存按钮图标，不实现使用基础组件默认图标
    func multicaseGroupPageSaveIcon() -> UIImage?

    /// 保存成功提示文案，不实现默认 Success
    func multicaseGroupPageSuccessMsg() -> String?
}

public extension MKLoRaSwiftMulticaseGroupPageProtocol {

    func multicaseGroupPageTitle() -> String? { nil }

    func multicaseGroupPageSwitchMsgFont() -> UIFont? { nil }

    func multicaseGroupPageSwitchMsgColor() -> UIColor? { nil }

    func multicaseGroupPageSaveIcon() -> UIImage? { nil }

    func multicaseGroupPageSuccessMsg() -> String? { nil }
}

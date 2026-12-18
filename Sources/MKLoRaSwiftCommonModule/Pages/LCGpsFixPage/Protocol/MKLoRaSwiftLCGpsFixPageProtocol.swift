//
//  MKLoRaSwiftLCGpsFixPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit

public protocol MKLoRaSwiftLCGpsFixPageProtocol: AnyObject {

    /// Positioning Timeout
    var timeout: String { get set }

    /// PDOP
    var pdop: String { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    // MARK: - Optional

    /// PDOP 的输入范围提示，默认 "5 ~ 100"
    var pdopRangeText: String { get }

    /// Positioning Timeout 的输入范围提示，默认 "30 ~ 600"
    var timeoutRangeText: String { get }

    /// Extra Positioning Duration，实现该属性才会显示对应的输入项。
    /// 对应 OC 的 `respondsToSelector:@selector(duration)` 判断：返回 nil 视为未实现。
    var duration: String? { get set }

    /// Extra Positioning Duration 的输入范围提示，默认 "30 ~ 600"
    var durationRangeText: String { get }

    /// Extrme Mode 开关，实现该属性才会显示对应的开关分组。
    /// 对应 OC 的 `respondsToSelector:@selector(extrmeMode)` 判断：返回 nil 视为未实现。
    var extrmeMode: Bool? { get set }

    /// Extrme Mode 开关文案，默认 "Extrme Mode"
    var extrmeModeTitle: String? { get }

    /// 保存按钮图标，不实现使用基础组件默认图标
    func lcGpsFixPageSaveIcon() -> UIImage?
}

public extension MKLoRaSwiftLCGpsFixPageProtocol {

    var pdopRangeText: String { "" }

    var timeoutRangeText: String { "" }

    var duration: String? {
        get { nil }
        set {}
    }

    var durationRangeText: String { "" }

    var extrmeMode: Bool? {
        get { nil }
        set {}
    }

    var extrmeModeTitle: String? { nil }

    func lcGpsFixPageSaveIcon() -> UIImage? { nil }
}

//
//  MKLoRaSwiftKeyboardManager.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit

import IQKeyboardManagerSwift

/// 键盘避让管理（替代 OC 版 MLInputDodger）。
///
/// OC 中每个输入页在 `viewDidAppear` 里执行：
/// ```
/// self.view.shiftHeightAsDodgeViewForMLInputDodger = 50.0f;
/// [self.view registerAsDodgeViewForMLInputDodgerWithOriginalY:self.view.frame.origin.y];
/// ```
/// Swift 版改为在页面 `viewDidLoad` 中调用 `registerDodgeView(_:shiftHeight:)`，
/// 由 IQKeyboardManager 统一完成键盘弹出时的视图位移与输入框滚动。
public enum MKLoRaSwiftKeyboardManager {

    /// 页面注册键盘避让
    /// - Parameters:
    ///   - view: 当前页面根视图
    ///   - shiftHeight: 键盘与输入框的最小间距，默认与 OC 的 50 保持一致
    public static func registerDodgeView(_ view: UIView, shiftHeight: CGFloat = 50) {
        let manager = IQKeyboardManager.shared
        manager.enable = true
        manager.keyboardDistanceFromTextField = shiftHeight
        // OC 的 MLInputDodger 没有键盘上方工具栏，保持一致
        manager.enableAutoToolbar = false
        // 点击空白处收起键盘，弥补 MLInputDodger 缺失的交互
        manager.shouldResignOnTouchOutside = true
    }
}

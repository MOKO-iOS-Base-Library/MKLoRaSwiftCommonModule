//
//  MKLoRaSwiftDefine.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation
import UIKit

import MKBaseSwiftModule
import MKSwiftCustomUI

/// 模块资源访问（对齐 OC `LOADICON(@"MKLoRaCommonModule", ...)`）
public enum MKLoRaSwiftResource {

    public static var bundle: Bundle {
        #if SWIFT_PACKAGE
        return Bundle.module
        #else
        return Bundle(for: MKLoRaSwiftResourceToken.self)
        #endif
    }

    /// 按名称读取模块内图片（不需要带 @2x/@3x 与后缀）
    public static func icon(name: String) -> UIImage? {
        UIImage(named: name, in: bundle, compatibleWith: nil)
    }
}

private final class MKLoRaSwiftResourceToken {}

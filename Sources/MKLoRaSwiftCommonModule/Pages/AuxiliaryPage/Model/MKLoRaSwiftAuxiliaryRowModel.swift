//
//  MKLoRaSwiftAuxiliaryRowModel.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit

public class MKLoRaSwiftAuxiliaryRowModel {

    /// 行标题
    public var title: String = ""

    /// 点击回调，fromViewController 为当前Auxiliary页面
    public var tapHandler: ((UIViewController) -> Void)?

    public init() {}

    public static func row(title: String,
                           tapHandler: ((UIViewController) -> Void)? = nil) -> MKLoRaSwiftAuxiliaryRowModel {
        let model = MKLoRaSwiftAuxiliaryRowModel()
        model.title = title
        model.tapHandler = tapHandler
        return model
    }
}

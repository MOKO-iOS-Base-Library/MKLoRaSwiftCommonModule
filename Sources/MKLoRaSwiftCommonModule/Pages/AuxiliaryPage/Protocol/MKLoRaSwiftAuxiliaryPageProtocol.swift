//
//  MKLoRaSwiftAuxiliaryPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftAuxiliaryPageProtocol: AnyObject {

    /// 行配置，点击行为在 tapHandler 中实现
    var rows: [MKLoRaSwiftAuxiliaryRowModel] { get }
}

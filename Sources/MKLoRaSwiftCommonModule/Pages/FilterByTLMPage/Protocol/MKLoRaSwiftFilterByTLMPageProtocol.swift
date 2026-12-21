//
//  MKLoRaSwiftFilterByTLMPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import UIKit

public protocol MKLoRaSwiftFilterByTLMPageProtocol: AnyObject {

    var pageTitle: String? { get set }

    var isOn: Bool { get set }

    /// 0:过滤所有TLM  1:过滤非加密类型TLM 2:过滤加密类型TLM
    var tlm: Int { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configFilterStatus(_ isOn: Bool, sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// 配置TLM版本
    /// - Parameters:
    ///   - version: 0:Do not filter data.  1:Unencrypted TLM data. 2:Encrypted TLM data.
    func configTLMVersion(_ version: Int, sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
}

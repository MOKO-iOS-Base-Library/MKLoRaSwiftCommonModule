//
//  MKLoRaSwiftScanReportPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftScanReportPageProtocol: AnyObject {

    /*
     0:No Scan & No report
     1:Timing scan & Immediately report
     2:Periodic scan & Immediately report
     3:Scan always on & Periodic report
     4:Periodic scan & Periodic report
     5:Scan always on & Timing report
     6:Timing scan & Timing report
     7:Periodic scan & Timing report
     */
    var strategy: Int { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    // MARK: - Optional

    /// 提供各扫描策略子页面的业务Model，不实现或返回nil时子页面不注入pageProtocol（保持旧行为）
    /// - Parameter row: 子页面在列表中的行号，0:Timing Scan & Immediately Report，1:Periodic Scan & Immediately Report，
    /// 2:Scan Always On & Periodic Report，3:Periodic Scan & Periodic Report，4:Scan Always On & Timing Report，
    /// 5:Timing Scan & Timing Report，6:Periodic Scan & Timing Report
    func scanReportPageChildProtocol(row: Int) -> Any?
}

public extension MKLoRaSwiftScanReportPageProtocol {

    func scanReportPageChildProtocol(row: Int) -> Any? { nil }
}

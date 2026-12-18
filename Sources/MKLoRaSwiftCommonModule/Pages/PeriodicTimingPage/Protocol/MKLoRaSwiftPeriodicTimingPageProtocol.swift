//
//  MKLoRaSwiftPeriodicTimingPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftPeriodicTimingPageProtocol: AnyObject {

    var duration: String { get set }

    var interval: String { get set }

    var pointList: [MKLoRaSwiftScanTimePointModel] { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(pointList: [MKLoRaSwiftScanTimePointModel],
                    sucBlock: @escaping () -> Void,
                    failedBlock: @escaping (NSError) -> Void)

    // MARK: - Optional

    /// 业务侧同步设备时间（基础库不依赖具体 SDK）
    func configDeviceTime(recordTime: Int64,
                          sucBlock: @escaping () -> Void,
                          failedBlock: @escaping (NSError) -> Void)

    /// 时间点分钟档位展示列表，默认00~59；仅支持00/10/20/30/40/50时返回该数组，数组下标即minuteGear
    func timePointMinuteGearList() -> [String]?
}

public extension MKLoRaSwiftPeriodicTimingPageProtocol {

    func configDeviceTime(recordTime: Int64,
                          sucBlock: @escaping () -> Void,
                          failedBlock: @escaping (NSError) -> Void) {}

    func timePointMinuteGearList() -> [String]? { nil }
}

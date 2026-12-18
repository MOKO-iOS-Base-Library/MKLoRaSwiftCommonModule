//
//  MKLoRaSwiftTimingReportSettingPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftTimingReportSettingPageProtocol: AnyObject {

    var pointList: [MKLoRaSwiftTimingReportSettingTimePointModel] { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(pointList: [MKLoRaSwiftTimingReportSettingTimePointModel],
                    sucBlock: @escaping () -> Void,
                    failedBlock: @escaping (NSError) -> Void)
}

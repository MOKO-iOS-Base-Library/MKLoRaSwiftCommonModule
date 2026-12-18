//
//  MKLoRaSwiftAlarmFunctionPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftAlarmFunctionPageProtocol: AnyObject {

    /// 0:No  1:Alert  2:SOS
    var alarmType: Int { get set }

    var exitTime: String { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// Alert Alarm Settings 子页的数据源，不实现时子页无数据
    var alertAlarmSettingsProtocol: MKLoRaSwiftAlertAlarmSettingsPageProtocol? { get }

    /// SOS Alarm Settings 子页的数据源，不实现时子页无数据
    var sosAlarmSettingsProtocol: MKLoRaSwiftSosAlarmSettingsPageProtocol? { get }
}

public extension MKLoRaSwiftAlarmFunctionPageProtocol {

    var alertAlarmSettingsProtocol: MKLoRaSwiftAlertAlarmSettingsPageProtocol? { nil }

    var sosAlarmSettingsProtocol: MKLoRaSwiftSosAlarmSettingsPageProtocol? { nil }
}

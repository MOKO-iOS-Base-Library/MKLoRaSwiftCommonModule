//
//  MKLoRaSwiftFilterSettingPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit

public protocol MKLoRaSwiftFilterSettingPageProtocol: AnyObject {

    // MARK: - required

    /// -127~0
    var rssi: Int { get set }

    /// 0:1M PHY (BLE 4.x)  1:1M PHY (BLE 5)  2:1M PHY (BLE 4.x + BLE 5)  3:Coded PHY(BLE 5)
    var phy: Int { get set }

    /// 0:Null  1:Only MAC  2:Only ADV Name  3:Only Raw Data
    /// 4:ADV Name & Raw Data  5:MAC & ADV Name & Raw Data  6:ADV Name | Raw Data
    var relationship: Int { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    // MARK: - Duplicate Data Filter（部分设备支持）

    func filterSettingPageShowDuplicateDataFilter() -> Bool

    var dataFilter: Int { get set }

    func dataFilterList() -> [String]

    // MARK: - 子页面跳转

    func filterSettingPagePushFilterByMac(from controller: UIViewController)

    func filterSettingPagePushFilterByAdvName(from controller: UIViewController)

    func filterSettingPagePushFilterByRawData(from controller: UIViewController)

    // MARK: - 文案

    func filterSettingPageTitle() -> String?
}

public extension MKLoRaSwiftFilterSettingPageProtocol {

    func filterSettingPageShowDuplicateDataFilter() -> Bool { false }

    var dataFilter: Int {
        get { 0 }
        set {}
    }

    func dataFilterList() -> [String] { [] }

    func filterSettingPagePushFilterByMac(from controller: UIViewController) {}

    func filterSettingPagePushFilterByAdvName(from controller: UIViewController) {}

    func filterSettingPagePushFilterByRawData(from controller: UIViewController) {}

    func filterSettingPageTitle() -> String? { nil }
}

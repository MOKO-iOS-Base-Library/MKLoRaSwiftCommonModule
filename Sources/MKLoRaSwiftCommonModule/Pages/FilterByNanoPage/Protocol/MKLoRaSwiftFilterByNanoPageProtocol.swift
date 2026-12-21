//
//  MKLoRaSwiftFilterByNanoPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import UIKit

public protocol MKLoRaSwiftFilterByNanoPageProtocol: AnyObject {

    var pageTitle: String? { get set }

    var isOn: Bool { get set }

    /// 0: All  1: Normal Adv Type  2: Trigger Adv Type
    var advType: Int { get set }

    /// 0: All  1: No Alarm  2: Cut-off Alarm  3: Button Alarm  4: Button Alarm and Cut-off Alarm
    var triggerStatus: Int { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
}

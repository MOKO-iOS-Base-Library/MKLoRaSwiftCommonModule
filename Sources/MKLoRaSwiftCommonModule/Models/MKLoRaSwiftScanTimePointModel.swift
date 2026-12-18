//
//  MKLoRaSwiftScanTimePointModel.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public class MKLoRaSwiftScanTimePointModel {

    /// 0~23
    public var hour: Int = 0

    /// 0~5，依次对应00/10/20/30/40/50分
    public var minuteGear: Int = 0

    public init() {}
}

//
//  MKLoRaSwiftTimeSegmentedTimePeriodModel.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public class MKLoRaSwiftTimeSegmentedTimePeriodModel {

    /// 0~23
    public var startHour: Int = 0

    /// 0-59
    public var startMinuteGear: Int = 0

    /// 0~23
    public var endHour: Int = 0

    /// 0-59
    public var endMinuteGear: Int = 0

    /// Report Interval   30s - 86400s
    public var interval: Int = 0

    public init() {}
}

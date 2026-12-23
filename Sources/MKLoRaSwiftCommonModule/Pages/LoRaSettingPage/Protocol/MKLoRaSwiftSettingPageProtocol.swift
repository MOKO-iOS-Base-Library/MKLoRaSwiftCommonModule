//
//  MKLoRaSwiftSettingPageProtocol.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

public protocol MKLoRaSwiftSettingPageProtocol: AnyObject {

    /// 1:ABP,2:OTAA
    var modem: Int { get set }

    /// OTAA模式/ABP模式
    var devEUI: String { get set }

    /// OTAA模式/ABP模式
    var appEUI: String { get set }

    /// OTAA模式
    var appKey: String { get set }

    /// OTAA模式/ABP模式
    var devAddr: String { get set }

    /// OTAA模式/ABP模式
    var nwkSKey: String { get set }

    /// OTAA模式/ABP模式
    var appSKey: String { get set }

    /// 0:AS923
    /// 1:AU915
    /// 2:CN470
    /// 3:CN779
    /// 4:EU433
    /// 5:EU868
    /// 6:KR920
    /// 7:IN865
    /// 8:US915
    /// 9:RU864
    /// 10:AS923-1
    /// 11:AS923-2
    /// 12:AS923-3
    /// 13:AS923-4
    var region: Int { get set }

    /// 底部是否需要高级选项
    var needAdvanceSetting: Bool { get set }

    /// 底部高级选项是否打开(needAdvanceSetting == YES情况下)
    var advancedStatus: Bool { get set }

    /// 当频段选择为US915、AU915和CN470时，CH设置项显示。
    var CHL: Int { get set }

    /// 当频段选择为US915、AU915和CN470时，CH设置项显示。
    var CHH: Int { get set }

    /// CN779, EU433, EU868, RU864
    var dutyIsOn: Bool { get set }

    var adrIsOn: Bool { get set }

    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// 用户主动选择了region，底部高级设置需要按照需求设置为默认值
    func configAdvanceSettingDefaultParams()

    func CHLValueList() -> [String]

    func CHHValueList() -> [String]

    func DRValueList() -> [String]

    // MARK: - Optional

    /// It is only used for CN470, CN779, EU433, EU868, KR920, IN865, RU864, AS923-1~4
    /// 0~15
    var join: Int? { get set }

    var DRL: Int? { get set }

    var DRH: Int? { get set }

    /// 1~255
    var ackLimit: String? { get set }

    /// 1~255
    var ackDelay: String? { get set }

    /// 标准 region 值（0~13，含义同 region），用于判断设置项是否显示。
    /// 默认等于 region；使用简化 region 值的产品需要实现该映射。
    func canonicalRegion() -> Int

    /// 当前 region 在 RegionList 中的下标。
    /// 默认等于 region；region 与列表下标不一致的产品需要实现。
    func regionListIndex() -> Int

    /// 自定义的 Region 列表（用于通用 region 值产品）
    func regionList() -> [String]

    func DRLValueList() -> [String]

    func DRHValueList() -> [String]
}

public extension MKLoRaSwiftSettingPageProtocol {

    var join: Int? {
        get { nil }
        set {}
    }

    var DRL: Int? {
        get { nil }
        set {}
    }

    var DRH: Int? {
        get { nil }
        set {}
    }

    var ackLimit: String? {
        get { nil }
        set {}
    }

    var ackDelay: String? {
        get { nil }
        set {}
    }

    func canonicalRegion() -> Int {
        region
    }

    func regionListIndex() -> Int {
        region
    }

    func regionList() -> [String] {
        ["AS923", "AU915", "EU868", "KR920", "IN865", "US915", "RU864", "AS923-1", "AS923-2", "AS923-3", "AS923-4"]
    }

    func DRLValueList() -> [String] {
        DRValueList()
    }

    func DRHValueList() -> [String] {
        let drlList = DRLValueList()
        var lowIndex = 0
        for (i, value) in drlList.enumerated() where Int(value) == DRL {
            lowIndex = i
            break
        }
        guard lowIndex < drlList.count else { return drlList }
        return Array(drlList[lowIndex...])
    }

    func CHNoteMsg() -> String {
        "*It is only used for US915,AU915"
    }

    func dutyCycleNoteMsg() -> String {
        "*It is only used for EU868 and RU864. Off: The uplink report interval will not be limit by region freqency. On:The uplink report interval will be limit by region freqency."
    }

    func DRForJoinNoteMsg() -> String {
        "*It is only used for EU868,KR920, IN865, RU864."
    }
}

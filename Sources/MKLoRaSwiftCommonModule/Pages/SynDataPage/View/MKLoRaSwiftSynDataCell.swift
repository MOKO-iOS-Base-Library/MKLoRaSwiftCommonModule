//
//  MKLoRaSwiftSynDataCell.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

private let mk_loraModule_common_synDataCellIdenty = "MKLoRaSwiftSynDataCellIdenty"

private let mk_loraModule_common_synDataMsgLabelFontSize: CGFloat = 14

public class MKLoRaSwiftSynDataCell: MKSwiftBaseCell {

    public var dataModel: [String: Any]? {
        didSet {
            updateContent()
        }
    }

    public var showMacAddress: Bool = false {
        didSet {
            macAddressLabel.isHidden = !showMacAddress
        }
    }

    public var showRSSI: Bool = false {
        didSet {
            rssiLabel.isHidden = !showRSSI
        }
    }

    public var showDeviceType: Bool = false {
        didSet {
            deviceTypeLabel.isHidden = !showDeviceType
        }
    }

    public var macTitle: String = "" {
        didSet {
            macAddressLabel.text = MKLoRaSwiftSynDataCell.macStringWithData(dataModel, title: MKValid.safeString(macTitle))
        }
    }

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKLoRaSwiftSynDataCell {
        if let cell = tableView.dequeueReusableCell(withIdentifier: mk_loraModule_common_synDataCellIdenty) as? MKLoRaSwiftSynDataCell {
            return cell
        }
        return MKLoRaSwiftSynDataCell(style: .default, reuseIdentifier: mk_loraModule_common_synDataCellIdenty)
    }

    public class func fetchCellHeight(_ dataDic: [String: Any]?,
                                      showMac: Bool,
                                      showRSSI: Bool,
                                      showDeviceType: Bool) -> CGFloat {
        let font = MKFont.font(mk_loraModule_common_synDataMsgLabelFontSize)
        var height: CGFloat = 30
        let timeString = "Time: " + timeStringWithData(dataDic)
        height += labelHeight(timeString, font: font)
        if showMac {
            height += 5 + labelHeight(macStringWithData(dataDic, title: "MAC Address:"), font: font)
        }
        if showRSSI {
            height += 5 + labelHeight(rssiStringWithData(dataDic), font: font)
        }
        if showDeviceType {
            height += 5 + labelHeight(deviceTypeStringWithData(dataDic), font: font)
        }
        var rawData = "Raw Data: N/A"
        if MKValid.isStringValid(dataDic?["rawData"]) {
            rawData = "Raw Data: " + MKValid.safeString(dataDic?["rawData"])
        }
        height += 5 + labelHeight(rawData, font: font)
        return height
    }

    /// 统一的时间展示字符串，兼容 date / dateDic / timestamp + timezone 三种存储格式
    public class func timeStringWithData(_ dataDic: [String: Any]?) -> String {
        if MKValid.isStringValid(dataDic?["date"]) {
            return MKValid.safeString(dataDic?["date"])
        }
        let dateDic = dataDic?["dateDic"] as? [String: Any]
        if MKValid.isDictValid(dateDic) {
            let year = MKValid.safeString(dateDic?["year"])
            let month = MKValid.safeString(dateDic?["month"])
            let day = MKValid.safeString(dateDic?["day"])
            let hour = MKValid.safeString(dateDic?["hour"])
            let minute = MKValid.safeString(dateDic?["minute"])
            let second = MKValid.safeString(dateDic?["second"])
            return "\(year)/\(month)/\(day) \(hour):\(minute):\(second)"
        }
        if MKValid.isStringValid(dataDic?["timestamp"]) {
            let timeZone = timeZoneString(integerValue(dataDic?["timezone"]))
            return "\(MKValid.safeString(dataDic?["timestamp"])) \(timeZone)"
        }
        return "N/A"
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .white
        contentView.addSubview(stackView)
        contentView.addSubview(lineView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()
        stackView.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(15)
            make.bottom.equalTo(-15)
        }
        lineView.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.bottom.equalTo(0)
            make.height.equalTo(MKLine.height)
        }
    }

    // MARK: - private method

    private class func labelHeight(_ text: String, font: UIFont) -> CGFloat {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineBreakMode = .byWordWrapping
        paragraphStyle.lineSpacing = 0
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .paragraphStyle: paragraphStyle,
        ]
        let size = (text as NSString).boundingRect(
            with: CGSize(width: MKScreen.width - 30, height: CGFloat.greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: attributes,
            context: nil
        ).size
        return max(ceil(size.height), font.lineHeight)
    }

    private class func macStringWithData(_ dataDic: [String: Any]?, title: String) -> String {
        if MKValid.isStringValid(dataDic?["macAddress"]) {
            return title + MKValid.safeString(dataDic?["macAddress"])
        }
        return title + "N/A"
    }

    private class func rssiStringWithData(_ dataDic: [String: Any]?) -> String {
        let rssi = dataDic?["rssi"]
        if MKValid.isStringValid(rssi) || MKValid.isNumberValid(rssi) {
            return "RSSI: \(stringValue(rssi))dBm"
        }
        return "RSSI: N/A"
    }

    private class func deviceTypeStringWithData(_ dataDic: [String: Any]?) -> String {
        if MKValid.isStringValid(dataDic?["deviceType"]) {
            return "Device Type: " + MKValid.safeString(dataDic?["deviceType"])
        }
        return "Device Type: N/A"
    }

    private class func timeZoneString(_ timezoneIndex: Int) -> String {
        let index = timezoneIndex + 24
        guard index >= 0, index < timeZoneList.count else {
            return ""
        }
        return timeZoneList[index]
    }

    private class func stringValue(_ value: Any?) -> String {
        if let string = value as? String {
            return string
        }
        if let number = value as? NSNumber {
            return number.stringValue
        }
        return ""
    }

    private class func integerValue(_ value: Any?) -> Int {
        if let string = value as? String {
            return Int(string) ?? 0
        }
        if let number = value as? NSNumber {
            return number.intValue
        }
        return 0
    }

    private func updateContent() {
        guard let dataModel = dataModel, MKValid.isDictValid(dataModel) else {
            return
        }
        timeLabel.text = "Time: " + MKLoRaSwiftSynDataCell.timeStringWithData(dataModel)
        macAddressLabel.text = MKLoRaSwiftSynDataCell.macStringWithData(dataModel, title: MKValid.safeString(macTitle))
        rssiLabel.text = MKLoRaSwiftSynDataCell.rssiStringWithData(dataModel)
        deviceTypeLabel.text = MKLoRaSwiftSynDataCell.deviceTypeStringWithData(dataModel)
        if MKValid.isStringValid(dataModel["rawData"]) {
            rawDataLabel.text = "Raw Data: " + MKValid.safeString(dataModel["rawData"])
        } else {
            rawDataLabel.text = "Raw Data: N/A"
        }

        macAddressLabel.isHidden = !showMacAddress
        rssiLabel.isHidden = !showRSSI
        deviceTypeLabel.isHidden = !showDeviceType
        setNeedsLayout()
    }

    private class func createMsgLabel() -> UILabel {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.fromHex(0x333333)
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(mk_loraModule_common_synDataMsgLabelFontSize)
        return msgLabel
    }

    // MARK: - getter

    private static let timeZoneList: [String] = [
        "UTC-12:00", "UTC-11:30", "UTC-11:00", "UTC-10:30", "UTC-10:00", "UTC-09:30",
        "UTC-09:00", "UTC-08:30", "UTC-08:00", "UTC-07:30", "UTC-07:00", "UTC-06:30",
        "UTC-06:00", "UTC-05:30", "UTC-05:00", "UTC-04:30", "UTC-04:00", "UTC-03:30",
        "UTC-03:00", "UTC-02:30", "UTC-02:00", "UTC-01:30", "UTC-01:00", "UTC-00:30",
        "UTC+00:00", "UTC+00:30", "UTC+01:00", "UTC+01:30", "UTC+02:00", "UTC+02:30",
        "UTC+03:00", "UTC+03:30", "UTC+04:00", "UTC+04:30", "UTC+05:00", "UTC+05:30",
        "UTC+06:00", "UTC+06:30", "UTC+07:00", "UTC+07:30", "UTC+08:00", "UTC+08:30",
        "UTC+09:00", "UTC+09:30", "UTC+10:00", "UTC+10:30", "UTC+11:00", "UTC+11:30",
        "UTC+12:00", "UTC+12:30", "UTC+13:00", "UTC+13:30", "UTC+14:00",
    ]

    private lazy var timeLabel: UILabel = {
        let timeLabel = MKLoRaSwiftSynDataCell.createMsgLabel()
        timeLabel.text = "Time:"
        timeLabel.numberOfLines = 0
        return timeLabel
    }()

    private lazy var macAddressLabel: UILabel = {
        let macAddressLabel = MKLoRaSwiftSynDataCell.createMsgLabel()
        macAddressLabel.text = "MAC Address:"
        return macAddressLabel
    }()

    private lazy var rssiLabel: UILabel = {
        let rssiLabel = MKLoRaSwiftSynDataCell.createMsgLabel()
        rssiLabel.text = "RSSI:"
        return rssiLabel
    }()

    private lazy var deviceTypeLabel: UILabel = {
        let deviceTypeLabel = MKLoRaSwiftSynDataCell.createMsgLabel()
        deviceTypeLabel.text = "Device Type:"
        return deviceTypeLabel
    }()

    private lazy var rawDataLabel: UILabel = {
        let rawDataLabel = MKLoRaSwiftSynDataCell.createMsgLabel()
        rawDataLabel.text = "Raw Data:"
        rawDataLabel.numberOfLines = 0
        return rawDataLabel
    }()

    private lazy var stackView: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [self.timeLabel,
                                                       self.macAddressLabel,
                                                       self.rssiLabel,
                                                       self.deviceTypeLabel,
                                                       self.rawDataLabel])
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.spacing = 5
        return stackView
    }()

    private lazy var lineView: UIView = {
        let lineView = UIView()
        lineView.backgroundColor = MKLine.color
        return lineView
    }()
}

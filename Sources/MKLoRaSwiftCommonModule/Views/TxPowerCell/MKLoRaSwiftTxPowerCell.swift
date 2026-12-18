//
//  MKLoRaSwiftTxPowerCell.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Cell Model
public class MKLoRaSwiftTxPowerCellModel {

    /// 当前Tx Power数值索引
    public var txPower: Int = 0

    /// 各档位dBm文案，顺序与设备数值索引一致，各产品档位不同由业务传入
    public var txPowerList: [String] = []

    /// 可选自定义括号说明文字；不设置则由基础库根据 txPowerList 动态生成
    public var customNoteText: String?

    public init() {}
}

// MARK: - Cell Delegate
public protocol MKLoRaSwiftTxPowerCellDelegate: AnyObject {

    /// 用户拖动slider改变了Tx Power
    /// - Parameter txPower: 当前Tx Power数值索引
    func mk_loraTxPowerCellValueChanged(_ txPower: Int)
}

// MARK: - Cell
public class MKLoRaSwiftTxPowerCell: MKSwiftBaseCell {

    public var dataModel: MKLoRaSwiftTxPowerCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKLoRaSwiftTxPowerCellDelegate?

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKLoRaSwiftTxPowerCell {
        let identifier = "MKLoRaSwiftTxPowerCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKLoRaSwiftTxPowerCell {

            return cell

        }

        return MKLoRaSwiftTxPowerCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(noteLabel)
        contentView.addSubview(valueLabel)
        contentView.addSubview(slider)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalToSuperview().offset(10)
            make.height.equalTo(msgLabel.font.lineHeight)
        }

        let noteSize = (noteLabel.text ?? "").size(withFont: noteLabel.font,
                                                   maxSize: CGSize(width: MKScreen.width - 2 * 15,
                                                                   height: .greatestFiniteMagnitude))

        noteLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.msgLabel.snp.bottom).offset(5)
            make.height.equalTo(noteSize.height)
        }

        slider.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalTo(self.valueLabel.snp.left).offset(-5)
            make.top.equalTo(self.noteLabel.snp.bottom).offset(10)
            make.height.equalTo(10)
        }

        valueLabel.snp.remakeConstraints { make in
            make.right.equalToSuperview().offset(-15)
            make.width.equalTo(60)
            make.centerY.equalTo(self.slider.snp.centerY)
            make.height.equalTo(valueLabel.font.lineHeight)
        }
    }

    // MARK: - event method

    @objc private func txPowerSliderValueChanged() {
        valueLabel.text = txPowerValueText(slider.value)
        delegate?.mk_loraTxPowerCellValueChanged(Int(slider.value))
    }

    // MARK: - private method

    private func txPowerValueText(_ sliderValue: Float) -> String {
        let index = Int(sliderValue)
        let txPowerList = dataModel?.txPowerList ?? []
        if index >= 0 && index < txPowerList.count {
            return txPowerList[index]
        }
        return "0dBm"
    }

    private func txPowerNoteText(_ txPowerList: [String]) -> String {
        if txPowerList.isEmpty {
            return ""
        }
        var noteList: [String] = []
        for txPower in txPowerList {
            var value = txPower.replacingOccurrences(of: "dBm", with: "")
            if !value.isEmpty && !value.hasPrefix("-") && value != "0" {
                //正数前面补上"+"
                value = "+" + value
            }
            noteList.append(value)
        }
        return "(\(noteList.joined(separator: ",")))"
    }

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        slider.maximumValue = (dataModel.txPowerList.count > 0) ? Float(dataModel.txPowerList.count - 1) : 0
        slider.value = Float(dataModel.txPower)
        if let customNoteText = dataModel.customNoteText, !customNoteText.isEmpty {
            noteLabel.text = customNoteText
        } else {
            noteLabel.text = txPowerNoteText(dataModel.txPowerList)
        }
        valueLabel.text = txPowerValueText(Float(dataModel.txPower))
        setNeedsLayout()
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(15)
        msgLabel.textColor = MKColor.defaultText
        msgLabel.text = "Tx Power"
        return msgLabel
    }()

    private lazy var noteLabel: UILabel = {
        let noteLabel = UILabel()
        noteLabel.font = MKFont.font(13)
        noteLabel.textColor = MKColor.rgb(223, 223, 223)
        noteLabel.textAlignment = .left
        noteLabel.numberOfLines = 0
        return noteLabel
    }()

    private lazy var slider: MKSwiftSlider = {
        let slider = MKSwiftSlider()
        slider.maximumValue = 0
        slider.minimumValue = 0
        slider.value = 0
        slider.addTarget(self, action: #selector(txPowerSliderValueChanged), for: .valueChanged)
        return slider
    }()

    private lazy var valueLabel: UILabel = {
        let valueLabel = UILabel()
        valueLabel.textColor = MKColor.defaultText
        valueLabel.textAlignment = .left
        valueLabel.font = MKFont.font(11)
        valueLabel.text = "0dBm"
        return valueLabel
    }()
}

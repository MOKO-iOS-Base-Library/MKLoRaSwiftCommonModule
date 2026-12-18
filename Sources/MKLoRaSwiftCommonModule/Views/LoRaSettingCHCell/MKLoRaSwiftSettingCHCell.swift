//
//  MKLoRaSwiftSettingCHCell.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

private let buttonWidth: CGFloat = 60
private let buttonHeight: CGFloat = 30
private let offset_X: CGFloat = 15
private let offset_Y: CGFloat = 10
private let msgLabelWidth: CGFloat = 200

// MARK: - Cell Model
public class MKLoRaSwiftSettingCHCellModel {

    /// 当前cell所在的index
    public var index: Int = 0

    /// 背景颜色，默认白色
    public var contentColor: UIColor = .white

    // MARK: 左侧label配置

    /// 左侧msg
    public var msg: String = ""

    /// 左侧msg字体颜色,默认#353535
    public var msgColor: UIColor?

    /// 左侧msg字体大小，默认15
    public var msgFont: UIFont?

    // MARK: 左侧按钮配置

    /// 最小值按钮是否可点击,默认是YES
    public var chLowButtonEnable: Bool = true

    /// 最小值列表
    public var chLowValueList: [String] = []

    /// 当前最小值所在列表的index
    public var chLowIndex: Int = 0

    /// 左侧按钮的背景颜色,默认#2F84D0
    public var chLowBackColor: UIColor?

    /// 左侧按钮的title颜色，默认白色
    public var chLowTitleColor: UIColor?

    /// 左侧按钮的title字体大小，默认15
    public var chLowLabelFont: UIFont?

    // MARK: 右侧label配置

    /// 最大值按钮是否可点击,默认是YES
    public var chHighButtonEnable: Bool = true

    /// 最大值列表
    public var chHighValueList: [String] = []

    /// 当前最大值所在列表的index
    public var chHighIndex: Int = 0

    /// 右侧按钮的背景颜色,默认#2F84D0
    public var chHighBackColor: UIColor?

    /// 右侧按钮的title颜色，默认白色
    public var chHighTitleColor: UIColor?

    /// 右侧按钮的title字体大小，默认15
    public var chHighLabelFont: UIFont?

    // MARK: 底部label配置

    /// 底部note标签内容
    public var noteMsg: String = ""

    /// note标签字体颜色,默认#353535
    public var noteMsgColor: UIColor?

    /// note标签字体大小,默认12
    public var noteMsgFont: UIFont?

    public init() {}

    /// 获取当前cell的高度
    public func cellHeightWithContentWidth(_ width: CGFloat) -> CGFloat {
        let msgFont = self.msgFont ?? MKFont.font(15)
        let msgSize = msg.size(withFont: msgFont,
                               maxSize: CGSize(width: msgLabelWidth, height: .greatestFiniteMagnitude))
        guard MKValid.isStringValid(noteMsg) else {
            //没有底部note内容
            return max(msgSize.height + 2 * offset_Y, 50)
        }
        //存在底部的note
        let noteFont = noteMsgFont ?? MKFont.font(12)
        let noteSize = noteMsg.size(withFont: noteFont,
                                    maxSize: CGSize(width: width - 2 * offset_X, height: .greatestFiniteMagnitude))
        return max(msgSize.height + 2 * offset_Y, 50) + noteSize.height + offset_Y
    }
}

// MARK: - Cell Delegate
public protocol MKLoRaSwiftSettingCHCellDelegate: AnyObject {

    /// 选择了右侧高位的列表
    /// - Parameters:
    ///   - value: 当前选中的值
    ///   - chHighIndex: 当前值在高位列表里面的index
    ///   - cellIndex: 当前cell所在的index
    func mk_loraSettingCHHighValueChanged(_ value: String, chHighIndex: Int, cellIndex: Int)

    /// 选择了左侧低位的列表
    /// - Parameters:
    ///   - value: 当前选中的值
    ///   - chLowIndex: 当前值在低位列表里面的index
    ///   - cellIndex: 当前cell所在的index
    func mk_loraSettingCHLowValueChanged(_ value: String, chLowIndex: Int, cellIndex: Int)
}

// MARK: - Cell
public class MKLoRaSwiftSettingCHCell: MKSwiftBaseCell {

    public var dataModel: MKLoRaSwiftSettingCHCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKLoRaSwiftSettingCHCellDelegate?

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKLoRaSwiftSettingCHCell {
        let identifier = "MKLoRaSwiftSettingCHCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKLoRaSwiftSettingCHCell {

            return cell

        }

        return MKLoRaSwiftSettingCHCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(chLowButton)
        contentView.addSubview(chHighButton)
        contentView.addSubview(noteLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        let msgLabelHeight = self.msgLabelHeight()
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(offset_X)
            make.width.equalTo(msgLabelWidth)
            make.top.equalTo(offset_Y)
            make.height.equalTo(msgLabelHeight)
        }

        chLowButton.snp.remakeConstraints { make in
            make.right.equalTo(chHighButton.snp.left).offset(-10)
            make.width.equalTo(buttonWidth)
            make.centerY.equalTo(msgLabel.snp.centerY)
            make.height.equalTo(buttonHeight)
        }

        chHighButton.snp.remakeConstraints { make in
            make.right.equalTo(-offset_X)
            make.width.equalTo(buttonWidth)
            make.centerY.equalTo(msgLabel.snp.centerY)
            make.height.equalTo(buttonHeight)
        }

        let noteSize = self.noteSize()
        noteLabel.snp.remakeConstraints { make in
            make.left.equalTo(offset_X)
            make.right.equalTo(-offset_X)
            make.bottom.equalTo(-offset_Y)
            make.height.equalTo(noteSize.height)
        }
    }

    // MARK: - event method

    @objc private func chLowButtonPressed() {
        guard let dataModel = dataModel, !dataModel.chLowValueList.isEmpty else { return }
        var index = 0
        for (i, value) in dataModel.chLowValueList.enumerated() where value == chLowButton.titleLabel?.text {
            index = i
            break
        }
        MKSwiftPickerView().showPickView(with: dataModel.chLowValueList, selectedRow: index) { [weak self] currentRow in
            guard let self = self, let dataModel = self.dataModel,
                  dataModel.chLowValueList.indices.contains(currentRow) else { return }
            self.chLowButton.setTitle(dataModel.chLowValueList[currentRow], for: .normal)
            dataModel.chLowIndex = currentRow
            self.delegate?.mk_loraSettingCHLowValueChanged(dataModel.chLowValueList[currentRow],
                                                           chLowIndex: currentRow,
                                                           cellIndex: dataModel.index)
        }
    }

    @objc private func chHighButtonPressed() {
        guard let dataModel = dataModel, !dataModel.chHighValueList.isEmpty else { return }
        var index = 0
        for (i, value) in dataModel.chHighValueList.enumerated() where value == chHighButton.titleLabel?.text {
            index = i
            break
        }
        MKSwiftPickerView().showPickView(with: dataModel.chHighValueList, selectedRow: index) { [weak self] currentRow in
            guard let self = self, let dataModel = self.dataModel,
                  dataModel.chHighValueList.indices.contains(currentRow) else { return }
            self.chHighButton.setTitle(dataModel.chHighValueList[currentRow], for: .normal)
            dataModel.chHighIndex = currentRow
            self.delegate?.mk_loraSettingCHHighValueChanged(dataModel.chHighValueList[currentRow],
                                                            chHighIndex: currentRow,
                                                            cellIndex: dataModel.index)
        }
    }

    // MARK: - private method

    private func updateContent() {
        guard let dataModel = dataModel,
              !dataModel.chHighValueList.isEmpty,
              !dataModel.chLowValueList.isEmpty,
              dataModel.chHighIndex < dataModel.chHighValueList.count,
              dataModel.chLowIndex < dataModel.chLowValueList.count else {
            return
        }

        chLowButton.isEnabled = dataModel.chLowButtonEnable
        chHighButton.isEnabled = dataModel.chHighButtonEnable
        contentView.backgroundColor = dataModel.contentColor
        msgLabel.text = MKValid.safeString(dataModel.msg)
        msgLabel.font = dataModel.msgFont ?? MKFont.font(15)
        msgLabel.textColor = dataModel.msgColor ?? MKColor.defaultText

        chHighButton.setTitle(dataModel.chHighValueList[dataModel.chHighIndex], for: .normal)
        chHighButton.titleLabel?.font = dataModel.chHighLabelFont ?? MKFont.font(15)
        chHighButton.backgroundColor = dataModel.chHighBackColor ?? MKColor.navBar
        chHighButton.setTitleColor(dataModel.chHighTitleColor ?? .white, for: .normal)

        chLowButton.setTitle(dataModel.chLowValueList[dataModel.chLowIndex], for: .normal)
        chLowButton.titleLabel?.font = dataModel.chLowLabelFont ?? MKFont.font(15)
        chLowButton.backgroundColor = dataModel.chLowBackColor ?? MKColor.navBar
        chLowButton.setTitleColor(dataModel.chLowTitleColor ?? .white, for: .normal)

        noteLabel.text = MKValid.safeString(dataModel.noteMsg)
        noteLabel.font = dataModel.noteMsgFont ?? MKFont.font(12)
        noteLabel.textColor = dataModel.noteMsgColor ?? MKColor.defaultText

        setNeedsLayout()
    }

    private func msgLabelHeight() -> CGFloat {
        let msgSize = (msgLabel.text ?? "").size(withFont: msgLabel.font,
                                                 maxSize: CGSize(width: msgLabelWidth, height: .greatestFiniteMagnitude))
        return max(msgSize.height, buttonHeight)
    }

    private func noteSize() -> CGSize {
        guard MKValid.isStringValid(noteLabel.text) else {
            return CGSize(width: 0, height: 0)
        }
        let width = contentView.frame.size.width - 2 * offset_X
        let noteSize = (noteLabel.text ?? "").size(withFont: noteLabel.font,
                                                   maxSize: CGSize(width: width, height: .greatestFiniteMagnitude))
        return CGSize(width: width, height: noteSize.height)
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.font = MKFont.font(15)
        msgLabel.textAlignment = .left
        msgLabel.numberOfLines = 0
        return msgLabel
    }()

    private lazy var chLowButton: UIButton = {
        let chLowButton = UIButton(type: .custom)
        chLowButton.backgroundColor = MKColor.navBar
        chLowButton.setTitleColor(.white, for: .normal)
        chLowButton.layer.masksToBounds = true
        chLowButton.layer.cornerRadius = 6
        chLowButton.addTarget(self, action: #selector(chLowButtonPressed), for: .touchUpInside)
        return chLowButton
    }()

    private lazy var chHighButton: UIButton = {
        let chHighButton = UIButton(type: .custom)
        chHighButton.backgroundColor = MKColor.navBar
        chHighButton.setTitleColor(.white, for: .normal)
        chHighButton.layer.masksToBounds = true
        chHighButton.layer.cornerRadius = 6
        chHighButton.addTarget(self, action: #selector(chHighButtonPressed), for: .touchUpInside)
        return chHighButton
    }()

    private lazy var noteLabel: UILabel = {
        let noteLabel = UILabel()
        noteLabel.textColor = MKColor.rgb(102, 102, 102)
        noteLabel.textAlignment = .left
        noteLabel.font = MKFont.font(12)
        noteLabel.numberOfLines = 0
        return noteLabel
    }()
}

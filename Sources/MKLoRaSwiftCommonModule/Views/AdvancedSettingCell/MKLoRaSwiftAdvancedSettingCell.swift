//
//  MKLoRaSwiftAdvancedSettingCell.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Cell Model
public class MKLoRaSwiftAdvancedSettingCellModel {

    /// 开关状态
    public var isOn: Bool = false

    /// 开关是否可改变状态,默认YES
    public var switchEnable: Bool = true

    /// 背景颜色，默认白色
    public var contentColor: UIColor = .white

    public init() {}
}

// MARK: - Cell Delegate
public protocol MKLoRaSwiftAdvancedSettingCellDelegate: AnyObject {

    func mk_loraSettingAdvanceCellSwitchStatusChanged(_ isOn: Bool)
}

// MARK: - Cell
/// cell高度设为80.f即可
public class MKLoRaSwiftAdvancedSettingCell: MKSwiftBaseCell {

    public var dataModel: MKLoRaSwiftAdvancedSettingCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKLoRaSwiftAdvancedSettingCellDelegate?

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKLoRaSwiftAdvancedSettingCell {
        let identifier = "MKLoRaSwiftAdvancedSettingCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKLoRaSwiftAdvancedSettingCell {

            return cell

        }

        return MKLoRaSwiftAdvancedSettingCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(noteLabel)
        contentView.addSubview(switchButton)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        switchButton.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(45)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(30)
        }

        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(switchButton.snp.left).offset(-5)
            make.top.equalTo(5)
            make.height.equalTo(MKFont.font(18).lineHeight)
        }

        let noteSize = (noteLabel.text ?? "").size(withFont: noteLabel.font,
                                                   maxSize: CGSize(width: MKScreen.width - 2 * 15 - 55,
                                                                   height: .greatestFiniteMagnitude))

        noteLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(switchButton.snp.left).offset(-5)
            make.top.equalTo(msgLabel.snp.bottom).offset(5)
            make.height.equalTo(noteSize.height)
        }
    }

    // MARK: - event method

    @objc private func switchButtonPressed() {
        switchButton.isSelected = !switchButton.isSelected
        let buttonImage = (switchButton.isSelected ? moduleIcon(name: "mk_swift_switchSelectedIcon") : moduleIcon(name: "mk_swift_switchUnselectedIcon"))
        switchButton.setImage(buttonImage, for: .normal)
        delegate?.mk_loraSettingAdvanceCellSwitchStatusChanged(switchButton.isSelected)
    }

    // MARK: - private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        contentView.backgroundColor = dataModel.contentColor
        switchButton.isEnabled = dataModel.switchEnable
        switchButton.isSelected = dataModel.isOn
        let buttonImage = (switchButton.isSelected ? moduleIcon(name: "mk_swift_switchSelectedIcon") : moduleIcon(name: "mk_swift_switchUnselectedIcon"))
        switchButton.setImage(buttonImage, for: .normal)
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.navBar
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(18)
        msgLabel.text = "Advanced Setting(Optional)"
        return msgLabel
    }()

    private lazy var switchButton: UIButton = {
        let switchButton = UIButton(type: .custom)
        switchButton.setImage(moduleIcon(name: "mk_swift_switchUnselectedIcon"), for: .normal)
        switchButton.addTarget(self, action: #selector(switchButtonPressed), for: .touchUpInside)
        return switchButton
    }()

    private lazy var noteLabel: UILabel = {
        let noteLabel = UILabel()
        noteLabel.textAlignment = .left
        noteLabel.textColor = MKColor.defaultText
        noteLabel.font = MKFont.font(13)
        noteLabel.numberOfLines = 0
        noteLabel.text = "Note:Please do not modify advanced settings unless necessary."
        return noteLabel
    }()
}

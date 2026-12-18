//
//  MKLoRaSwiftDebuggerCell.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Cell Model
public class MKLoRaSwiftDebuggerCellModel {

    public var index: Int = 0
    public var timeMsg: String = ""
    public var selected: Bool = false
    public var logInfo: String = ""

    public init() {}
}

// MARK: - Cell Delegate
public protocol MKLoRaSwiftDebuggerCellDelegate: AnyObject {

    func mk_loraModuleDebuggerCellSelectedChanged(_ index: Int, selected: Bool)
}

// MARK: - Cell
public class MKLoRaSwiftDebuggerCell: MKSwiftBaseCell {

    public var dataModel: MKLoRaSwiftDebuggerCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKLoRaSwiftDebuggerCellDelegate?

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKLoRaSwiftDebuggerCell {
        let identifier = "MKLoRaSwiftDebuggerCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKLoRaSwiftDebuggerCell {

            return cell

        }

        return MKLoRaSwiftDebuggerCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(backButton)
        backButton.addSubview(selectedIcon)
        backButton.addSubview(msgLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        backButton.snp.remakeConstraints { make in
            make.edges.equalToSuperview()
        }

        selectedIcon.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.width.equalTo(25)
            make.centerY.equalTo(self.contentView.snp.centerY)
            make.height.equalTo(25)
        }

        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(self.selectedIcon.snp.right).offset(5)
            make.right.equalToSuperview().offset(-15)
            make.centerY.equalTo(self.contentView.snp.centerY)
            make.height.equalTo(msgLabel.font.lineHeight)
        }
    }

    // MARK: - event method

    @objc private func backButtonPressed() {
        backButton.isSelected = !backButton.isSelected
        updateIcon()
        delegate?.mk_loraModuleDebuggerCellSelectedChanged(dataModel?.index ?? 0, selected: backButton.isSelected)
    }

    // MARK: - private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        msgLabel.text = MKValid.safeString(dataModel.timeMsg)
        backButton.isSelected = dataModel.selected
        updateIcon()
    }

    private func updateIcon() {
        let iconName = backButton.isSelected ? "mk_loraModule_debuggerSelected" : "mk_loraModule_debuggerUnselected"
        selectedIcon.image = MKLoRaSwiftResource.icon(name: iconName)
    }

    // MARK: - getter

    private lazy var backButton: UIButton = {
        let backButton = UIButton(type: .custom)
        backButton.addTarget(self, action: #selector(backButtonPressed), for: .touchUpInside)
        return backButton
    }()

    private lazy var selectedIcon: UIImageView = {
        let selectedIcon = UIImageView()
        return selectedIcon
    }()

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(15)
        return msgLabel
    }()
}

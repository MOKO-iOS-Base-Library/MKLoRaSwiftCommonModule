//
//  MKLoRaSwiftSettingAccountCell.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Cell Model
public class MKLoRaSwiftSettingAccountCellModel {

    public var account: String = ""

    public init() {}
}

// MARK: - Cell Delegate
public protocol MKLoRaSwiftSettingAccountCellDelegate: AnyObject {

    func mk_loraSettingAccountCellLogoutBtnPressed()
}

// MARK: - Cell
public class MKLoRaSwiftSettingAccountCell: MKSwiftBaseCell {

    public var dataModel: MKLoRaSwiftSettingAccountCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKLoRaSwiftSettingAccountCellDelegate?

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKLoRaSwiftSettingAccountCell {
        let identifier = "MKLoRaSwiftSettingAccountCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKLoRaSwiftSettingAccountCell {

            return cell

        }

        return MKLoRaSwiftSettingAccountCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(logoutBtn)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalTo(self.logoutBtn.snp.left).offset(-15)
            make.centerY.equalToSuperview()
            make.height.equalTo(msgLabel.font.lineHeight)
        }

        logoutBtn.snp.remakeConstraints { make in
            make.right.equalToSuperview().offset(-15)
            make.width.equalTo(85)
            make.centerY.equalToSuperview()
            make.height.equalTo(30)
        }
    }

    // MARK: - event method

    @objc private func logoutBtnPressed() {
        delegate?.mk_loraSettingAccountCellLogoutBtnPressed()
    }

    // MARK: - private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        msgLabel.text = "Account:" + MKValid.safeString(dataModel.account)
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(15)
        return msgLabel
    }()

    private lazy var logoutBtn: UILabel = {
        let logoutBtn = UILabel()
        logoutBtn.textColor = MKColor.navBar
        logoutBtn.textAlignment = .right
        logoutBtn.font = MKFont.font(13)
        logoutBtn.text = "Logout"
        logoutBtn.mk_addTapAction(target: self, selector: #selector(logoutBtnPressed))
        return logoutBtn
    }()
}

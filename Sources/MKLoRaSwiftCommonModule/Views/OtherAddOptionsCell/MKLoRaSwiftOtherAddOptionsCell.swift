//
//  MKLoRaSwiftOtherAddOptionsCell.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Cell Model
public class MKLoRaSwiftOtherAddOptionsCellModel {

    public var index: Int = 0
    public var msg: String = ""

    public init() {}
}

// MARK: - Cell Delegate
public protocol MKLoRaSwiftOtherAddOptionsCellDelegate: AnyObject {

    func mk_loraModuleOtherAddOptionsCellAddPressed(_ index: Int)
}

// MARK: - Cell
public class MKLoRaSwiftOtherAddOptionsCell: MKSwiftBaseCell {

    public var dataModel: MKLoRaSwiftOtherAddOptionsCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKLoRaSwiftOtherAddOptionsCellDelegate?

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKLoRaSwiftOtherAddOptionsCell {
        let identifier = "MKLoRaSwiftOtherAddOptionsCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKLoRaSwiftOtherAddOptionsCell {

            return cell

        }

        return MKLoRaSwiftOtherAddOptionsCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(addButton)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        addButton.snp.remakeConstraints { make in
            make.right.equalToSuperview().offset(-15)
            make.width.equalTo(30)
            make.centerY.equalToSuperview()
            make.height.equalTo(30)
        }

        msgLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalTo(self.addButton.snp.left).offset(-15)
            make.centerY.equalToSuperview()
            make.height.equalTo(msgLabel.font.lineHeight)
        }
    }

    // MARK: - event method

    @objc private func addButtonPressed() {
        delegate?.mk_loraModuleOtherAddOptionsCellAddPressed(dataModel?.index ?? 0)
    }

    // MARK: - private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        msgLabel.text = MKValid.safeString(dataModel.msg)
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(15)
        return msgLabel
    }()

    private lazy var addButton: UIButton = {
        let addButton = UIButton(type: .custom)
        addButton.setImage(MKLoRaSwiftResource.icon(name: "mk_loraModule_filterEdit_addIcon"), for: .normal)
        addButton.addTarget(self, action: #selector(addButtonPressed), for: .touchUpInside)
        return addButton
    }()
}

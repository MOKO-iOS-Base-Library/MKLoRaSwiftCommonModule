//
//  MKLoRaSwiftOtherTypeContentCell.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Cell Model
public class MKLoRaSwiftOtherTypeContentCellModel {

    /// 当前cell所处Block号
    public var blockNumber: Int = 0

    /// 当前cell在blockNumber中的index
    public var blockIndex: Int = 0

    public var msg: String = ""
    public var dataType: String = ""
    public var startIndex: String = ""
    public var endIndex: String = ""
    public var unitMsg: String = ""

    public init() {}
}

// MARK: - Cell Delegate
public protocol MKLoRaSwiftOtherTypeContentCellDelegate: AnyObject {

    func mk_loraModuleOtherCellDeleted(_ blockNumber: Int, blockIndex: Int)

    func mk_loraModuleOtherCellDataTypeChanged(_ dataType: String, blockNumber: Int, blockIndex: Int)

    func mk_loraModuleOtherCellStartIndexChanged(_ startIndex: String, blockNumber: Int, blockIndex: Int)

    func mk_loraModuleOtherCellEndIndexChanged(_ endIndex: String, blockNumber: Int, blockIndex: Int)
}

// MARK: - Cell
public class MKLoRaSwiftOtherTypeContentCell: MKSwiftBaseCell {

    public var dataModel: MKLoRaSwiftOtherTypeContentCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKLoRaSwiftOtherTypeContentCellDelegate?

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKLoRaSwiftOtherTypeContentCell {
        let identifier = "MKLoRaSwiftOtherTypeContentCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKLoRaSwiftOtherTypeContentCell {

            return cell

        }

        return MKLoRaSwiftOtherTypeContentCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(dataTypeTextField)
        contentView.addSubview(startTextField)
        contentView.addSubview(symbolLabel)
        contentView.addSubview(endTextField)
        contentView.addSubview(unitLabel)
        contentView.addSubview(deleteButton)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        let msgHeight = msgLabel.font.lineHeight

        msgLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.width.equalTo(80)
            make.centerY.equalToSuperview()
            make.height.equalTo(msgHeight)
        }

        dataTypeTextField.snp.remakeConstraints { make in
            make.left.equalTo(self.msgLabel.snp.right).offset(5)
            make.width.equalTo(50)
            make.centerY.equalToSuperview()
            make.height.equalTo(20)
        }

        startTextField.snp.remakeConstraints { make in
            make.left.equalTo(self.dataTypeTextField.snp.right).offset(15)
            make.width.equalTo(40)
            make.centerY.equalToSuperview()
            make.height.equalTo(20)
        }

        symbolLabel.snp.remakeConstraints { make in
            make.left.equalTo(self.startTextField.snp.right).offset(5)
            make.width.equalTo(15)
            make.centerY.equalToSuperview()
            make.height.equalTo(20)
        }

        endTextField.snp.remakeConstraints { make in
            make.left.equalTo(self.symbolLabel.snp.right).offset(5)
            make.width.equalTo(40)
            make.centerY.equalToSuperview()
            make.height.equalTo(20)
        }

        unitLabel.snp.remakeConstraints { make in
            make.left.equalTo(self.endTextField.snp.right).offset(5)
            make.width.equalTo(30)
            make.centerY.equalToSuperview()
            make.height.equalTo(msgHeight)
        }

        deleteButton.snp.remakeConstraints { make in
            make.right.equalToSuperview().offset(-15)
            make.width.equalTo(30)
            make.centerY.equalToSuperview()
            make.height.equalTo(30)
        }
    }

    // MARK: - event method

    @objc private func deleteButtonPressed() {
        delegate?.mk_loraModuleOtherCellDeleted(dataModel?.blockNumber ?? 0, blockIndex: dataModel?.blockIndex ?? 0)
    }

    // MARK: - private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        msgLabel.text = MKValid.safeString(dataModel.msg)
        dataTypeTextField.text = MKValid.safeString(dataModel.dataType)
        startTextField.text = MKValid.safeString(dataModel.startIndex)
        endTextField.text = MKValid.safeString(dataModel.endIndex)
        unitLabel.text = MKValid.safeString(dataModel.unitMsg)
    }

    // MARK: - getter

    private lazy var deleteButton: UIButton = {
        let deleteButton = UIButton(type: .custom)
        deleteButton.setImage(MKLoRaSwiftResource.icon(name: "mk_loraModule_filterEdit_subIcon"), for: .normal)
        deleteButton.addTarget(self, action: #selector(deleteButtonPressed), for: .touchUpInside)
        return deleteButton
    }()

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(12)
        return msgLabel
    }()

    private lazy var dataTypeTextField: MKSwiftTextField = {
        let textField = createTextField(placeHolder: "Data Type", textType: .hexCharOnly, maxLength: 2)
        textField.textChangedBlock = { [weak self] text in
            guard let self = self else { return }
            self.delegate?.mk_loraModuleOtherCellDataTypeChanged(text,
                                                                 blockNumber: self.dataModel?.blockNumber ?? 0,
                                                                 blockIndex: self.dataModel?.blockIndex ?? 0)
        }
        return textField
    }()

    private lazy var startTextField: MKSwiftTextField = {
        let textField = createTextField(placeHolder: "1~29", textType: .realNumberOnly, maxLength: 2)
        textField.textChangedBlock = { [weak self] text in
            guard let self = self else { return }
            self.delegate?.mk_loraModuleOtherCellStartIndexChanged(text,
                                                                   blockNumber: self.dataModel?.blockNumber ?? 0,
                                                                   blockIndex: self.dataModel?.blockIndex ?? 0)
        }
        return textField
    }()

    private lazy var symbolLabel: UILabel = {
        let symbolLabel = UILabel()
        symbolLabel.textColor = MKColor.defaultText
        symbolLabel.textAlignment = .center
        symbolLabel.font = MKFont.font(12)
        symbolLabel.text = "~"
        return symbolLabel
    }()

    private lazy var endTextField: MKSwiftTextField = {
        let textField = createTextField(placeHolder: "1~29", textType: .realNumberOnly, maxLength: 2)
        textField.textChangedBlock = { [weak self] text in
            guard let self = self else { return }
            self.delegate?.mk_loraModuleOtherCellEndIndexChanged(text,
                                                                 blockNumber: self.dataModel?.blockNumber ?? 0,
                                                                 blockIndex: self.dataModel?.blockIndex ?? 0)
        }
        return textField
    }()

    private lazy var unitLabel: UILabel = {
        let unitLabel = UILabel()
        unitLabel.textColor = MKColor.defaultText
        unitLabel.textAlignment = .right
        unitLabel.font = MKFont.font(12)
        return unitLabel
    }()

    private func createTextField(placeHolder: String, textType: MKSwiftTextFieldType, maxLength: Int) -> MKSwiftTextField {
        let textField = MKSwiftTextField(textFieldType: textType)
        textField.text = ""
        textField.placeholder = placeHolder
        textField.maxLength = maxLength
        textField.font = MKFont.font(12)
        textField.textColor = MKColor.defaultText
        textField.textAlignment = .left
        textField.layer.masksToBounds = true
        textField.layer.borderWidth = 0.5
        textField.layer.borderColor = MKColor.rgb(162, 162, 162).cgColor
        textField.layer.cornerRadius = 6
        return textField
    }
}

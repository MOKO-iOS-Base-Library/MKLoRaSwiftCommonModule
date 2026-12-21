//
//  MKLoRaSwiftFilterRelationshipCell.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Cell Model
public class MKLoRaSwiftFilterRelationshipCellModel {

    public var index: Int = 0
    public var msg: String = ""
    public var dataListIndex: Int = 0
    public var dataList: [String] = []

    public init() {}
}

// MARK: - Cell Delegate
public protocol MKLoRaSwiftFilterRelationshipCellDelegate: AnyObject {

    func mk_loraFilterRelationshipChanged(_ index: Int, dataListIndex: Int)
}

// MARK: - Cell
public class MKLoRaSwiftFilterRelationshipCell: MKSwiftBaseCell {

    public var dataModel: MKLoRaSwiftFilterRelationshipCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKLoRaSwiftFilterRelationshipCellDelegate?

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKLoRaSwiftFilterRelationshipCell {
        let identifier = "MKLoRaSwiftFilterRelationshipCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKLoRaSwiftFilterRelationshipCell {

            return cell

        }

        return MKLoRaSwiftFilterRelationshipCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(rightButton)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalTo(contentView.snp.centerX).offset(-3)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }

        rightButton.snp.remakeConstraints { make in
            make.left.equalTo(contentView.snp.centerX).offset(1)
            make.right.equalToSuperview().offset(-15)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(30)
        }
    }

    // MARK: - event method

    @objc private func rightButtonPressed() {
        // 如果想要键盘取消第一响应者，则需要发出MKTextFieldNeedHiddenKeyboard通知即可
        NotificationCenter.default.post(name: NSNotification.Name("MKTextFieldNeedHiddenKeyboard"), object: nil)
        guard let dataModel = dataModel, !dataModel.dataList.isEmpty else { return }
        var index = 0
        for (i, value) in dataModel.dataList.enumerated() {
            if rightButton.titleLabel?.text == value {
                index = i
                break
            }
        }
        let pickView = MKSwiftPickerView()
        pickView.showPickView(with: dataModel.dataList, selectedRow: index, selectionHandler: { [weak self] currentRow in
            guard let self = self, let dataModel = self.dataModel else { return }
            dataModel.dataListIndex = currentRow
            self.rightButton.setTitle(dataModel.dataList[currentRow], for: .normal)
            self.delegate?.mk_loraFilterRelationshipChanged(dataModel.index, dataListIndex: currentRow)
        })
    }

    // MARK: - private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        msgLabel.text = MKValid.safeString(dataModel.msg)
        if dataModel.dataList.isEmpty || dataModel.dataListIndex >= dataModel.dataList.count {
            return
        }
        rightButton.setTitle(dataModel.dataList[dataModel.dataListIndex], for: .normal)
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textAlignment = .left
        msgLabel.textColor = MKColor.defaultText
        msgLabel.font = MKFont.font(13)
        return msgLabel
    }()

    private lazy var rightButton: UIButton = {
        let rightButton = MKSwiftUIAdaptor.createRoundedButton(title: "",
                                                               target: self,
                                                               action: #selector(rightButtonPressed))
        rightButton.titleLabel?.font = MKFont.font(12)
        return rightButton
    }()
}

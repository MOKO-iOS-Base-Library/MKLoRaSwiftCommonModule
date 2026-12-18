//
//  MKLoRaSwiftMulticaseGroupController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftMulticaseGroupController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftMulticaseGroupPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextSwitchCellModel] = []

    private var section1List: [MKSwiftTextFieldCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        pageProtocol?.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSectionDatas()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func saveDataToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        pageProtocol?.configData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            var successMsg = "Success"
            if let msg = self.pageProtocol?.multicaseGroupPageSuccessMsg(), !msg.isEmpty {
                successMsg = msg
            }
            self.view.showCentralToast(successMsg)
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = pageTitle
        if let msgFont = pageProtocol?.multicaseGroupPageSwitchMsgFont() {
            cellModel.msgFont = msgFont
        }
        if let msgColor = pageProtocol?.multicaseGroupPageSwitchMsgColor() {
            cellModel.msgColor = msgColor
        }
        cellModel.isOn = pageProtocol?.isOn ?? false
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let m1 = MKSwiftTextFieldCellModel()
        m1.index = 0
        m1.msg = "McAddr"
        m1.textFieldTextFont = MKFont.font(13)
        m1.textFieldType = .hexCharOnly
        m1.clearButtonMode = .always
        m1.maxLength = 8
        m1.textFieldValue = pageProtocol?.mcAddr ?? ""
        section1List.append(m1)

        let m2 = MKSwiftTextFieldCellModel()
        m2.index = 1
        m2.msg = "McAppSkey"
        m2.textFieldTextFont = MKFont.font(13)
        m2.textFieldType = .hexCharOnly
        m2.clearButtonMode = .always
        m2.maxLength = 32
        m2.textFieldValue = pageProtocol?.mcAppSkey ?? ""
        section1List.append(m2)

        let m3 = MKSwiftTextFieldCellModel()
        m3.index = 2
        m3.msg = "McNwkSkey"
        m3.textFieldTextFont = MKFont.font(13)
        m3.textFieldType = .hexCharOnly
        m3.clearButtonMode = .always
        m3.maxLength = 32
        m3.textFieldValue = pageProtocol?.mcNwkSkey ?? ""
        section1List.append(m3)
    }

    private var pageTitle: String {
        if let title = pageProtocol?.multicaseGroupPageTitle(), !title.isEmpty {
            return title
        }
        return "Multicase Group"
    }

    // MARK: - UI

    private func loadSubViews() {
        let saveIcon = pageProtocol?.multicaseGroupPageSaveIcon()
            ?? MKLoRaSwiftResource.icon(name: "mk_loraModule_loraDeviceMode_slotSaveIcon")
        rightButton.setImage(saveIcon, for: .normal)
        defaultTitle = pageTitle
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftMulticaseGroupController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftMulticaseGroupController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        2
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return section0List.count }
        if section == 1 { return ((pageProtocol?.isOn ?? false) ? section1List.count : 0) }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
        cell.dataModel = section1List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
extension MKLoRaSwiftMulticaseGroupController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            pageProtocol?.isOn = isOn
            section0List[0].isOn = isOn
            tableView.mk_reloadSection(1, with: .none)
            return
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKLoRaSwiftMulticaseGroupController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            pageProtocol?.mcAddr = textValue
            section1List[0].textFieldValue = textValue
            return
        }
        if index == 1 {
            pageProtocol?.mcAppSkey = textValue
            section1List[1].textFieldValue = textValue
            return
        }
        if index == 2 {
            pageProtocol?.mcNwkSkey = textValue
            section1List[2].textFieldValue = textValue
            return
        }
    }
}

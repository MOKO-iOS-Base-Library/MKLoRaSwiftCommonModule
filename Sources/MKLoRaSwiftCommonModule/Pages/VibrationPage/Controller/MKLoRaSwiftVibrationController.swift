//
//  MKLoRaSwiftVibrationController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftVibrationController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftVibrationPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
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
        configDataToDevice()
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

    private func configDataToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        pageProtocol?.configData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Shock Detection"
        cellModel.isOn = pageProtocol?.isOn ?? false
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        var textFieldList: [MKSwiftTextFieldCellModel] = []

        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Report Interval"
        cellModel1.textPlaceholder = "3~255"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.maxLength = 3
        cellModel1.unit = "s"
        cellModel1.textFieldValue = pageProtocol?.reportInterval ?? ""
        textFieldList.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Shock Timeout"
        cellModel2.textPlaceholder = "1~20"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.maxLength = 2
        cellModel2.unit = "s"
        cellModel2.textFieldValue = pageProtocol?.vibrationTimeout ?? ""
        textFieldList.append(cellModel2)

        if pageProtocol?.hideShockThresholds ?? false {
            section1List.append(contentsOf: textFieldList)
            return
        }

        let cellModel3 = MKSwiftTextFieldCellModel()
        cellModel3.index = 2
        cellModel3.msg = "Shock Thresholds"
        cellModel3.textPlaceholder = "10~255"
        cellModel3.textFieldType = .realNumberOnly
        cellModel3.maxLength = 3
        cellModel3.unit = "x10mg"
        cellModel3.textFieldValue = pageProtocol?.vibrationThresholds ?? ""
        textFieldList.append(cellModel3)

        section1List.append(contentsOf: orderedTextFieldList(textFieldList))
    }

    private func orderedTextFieldList(_ list: [MKSwiftTextFieldCellModel]) -> [MKSwiftTextFieldCellModel] {
        guard let order = pageProtocol?.textFieldOrder else {
            return list
        }
        if order.count != list.count {
            return list
        }
        var result: [MKSwiftTextFieldCellModel] = []
        for index in order {
            guard let target = list.first(where: { $0.index == index }) else {
                return list
            }
            result.append(target)
        }
        return result
    }

    // MARK: - UI

    private func loadSubViews() {
        rightButton.setImage(MKLoRaSwiftResource.icon(name: "mk_loraModule_loraDeviceMode_slotSaveIcon"), for: .normal)
        defaultTitle = "Shock Detection"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftVibrationController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftVibrationController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        2
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        return section1List.count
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
extension MKLoRaSwiftVibrationController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            let cellModel = section0List[0]
            cellModel.isOn = isOn
            pageProtocol?.isOn = isOn
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKLoRaSwiftVibrationController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        for cellModel in section1List where cellModel.index == index {
            cellModel.textFieldValue = textValue
            break
        }
        if index == 0 {
            pageProtocol?.reportInterval = textValue
            return
        }
        if index == 1 {
            pageProtocol?.vibrationTimeout = textValue
            return
        }
        if index == 2 {
            pageProtocol?.vibrationThresholds = textValue
            return
        }
    }
}

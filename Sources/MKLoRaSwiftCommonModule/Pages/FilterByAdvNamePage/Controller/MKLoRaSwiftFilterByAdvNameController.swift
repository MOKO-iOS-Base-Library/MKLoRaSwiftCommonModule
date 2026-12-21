//
//  MKLoRaSwiftFilterByAdvNameController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftFilterByAdvNameController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftFilterByAdvNamePageProtocol?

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
        readDatasFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - interface

    private func readDatasFromDevice() {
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
        var nameList: [String] = []
        for cellModel in section1List {
            nameList.append(cellModel.textFieldValue)
        }
        pageProtocol?.configData(nameList: nameList, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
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
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Precise Match"
        cellModel1.isOn = pageProtocol?.match ?? false
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Reverse Filter"
        cellModel2.isOn = pageProtocol?.filter ?? false
        section0List.append(cellModel2)
    }

    private func loadSection1Datas() {
        guard let nameList = pageProtocol?.nameList else { return }
        for (i, name) in nameList.enumerated() {
            let cellModel = MKSwiftTextFieldCellModel()
            cellModel.index = i
            cellModel.msg = "ADV Name \(i + 1)"
            cellModel.textPlaceholder = "1-20 Characters"
            cellModel.textFieldType = .normal
            cellModel.textFieldValue = name
            cellModel.maxLength = 20
            section1List.append(cellModel)
        }
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = pageProtocol?.pageTitle
        rightButton.setImage(MKLoRaSwiftResource.icon(name: "mk_loraModule_loraDeviceMode_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftFilterByAdvNameController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 1 {
            return 35
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 44
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if section == 1 {
            let headerModel = MKSwiftFilterEditSectionHeaderViewModel()
            headerModel.index = 0
            headerModel.msg = "Edit ADV Name"
            let headerView = MKSwiftFilterEditSectionHeaderView.dequeueHeader(with: tableView)
            headerView.dataModel = headerModel
            headerView.delegate = self
            return headerView
        }
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = MKSwiftTableSectionLineHeaderModel()
        return headerView
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftFilterByAdvNameController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            return section1List.count
        }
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
extension MKLoRaSwiftFilterByAdvNameController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Precise Match
            pageProtocol?.match = isOn
            let cellModel = section0List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 1 {
            // Reverse Filter
            pageProtocol?.filter = isOn
            let cellModel = section0List[1]
            cellModel.isOn = isOn
            return
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKLoRaSwiftFilterByAdvNameController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index >= section1List.count {
            return
        }
        let cellModel = section1List[index]
        cellModel.textFieldValue = textValue
    }
}

// MARK: - MKSwiftFilterEditSectionHeaderViewDelegate
extension MKLoRaSwiftFilterByAdvNameController: MKSwiftFilterEditSectionHeaderViewDelegate {

    // 加号点击事件
    public func mk_filterEditSectionHeaderView_addButtonPressed(index: Int) {
        if section1List.count >= 10 {
            view.showCentralToast("You can set up to 10 filters!")
            return
        }
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = section1List.count
        cellModel.msg = "ADV Name \(section1List.count + 1)"
        cellModel.textPlaceholder = "1-20 Characters"
        cellModel.textFieldType = .normal
        cellModel.textFieldValue = ""
        cellModel.maxLength = 20
        section1List.append(cellModel)
        tableView.mk_reloadSection(1, with: .none)
    }

    // 减号点击事件
    public func mk_filterEditSectionHeaderView_subButtonPressed(index: Int) {
        if section1List.count == 0 {
            return
        }
        section1List.removeLast()
        tableView.mk_reloadSection(1, with: .none)
    }
}

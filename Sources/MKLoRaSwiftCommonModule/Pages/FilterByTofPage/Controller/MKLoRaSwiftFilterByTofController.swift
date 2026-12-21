//
//  MKLoRaSwiftFilterByTofController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftFilterByTofController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftFilterByTofPageProtocol?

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
        var codeList: [String] = []
        for cellModel in section1List {
            codeList.append(cellModel.textFieldValue)
        }
        pageProtocol?.configData(codeList: codeList, sucBlock: { [weak self] in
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
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "BXP-TOF"
        cellModel.isOn = pageProtocol?.isOn ?? false
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let codeList = pageProtocol?.codeList ?? []
        for i in 0..<codeList.count {
            let cellModel = MKSwiftTextFieldCellModel()
            cellModel.index = i
            cellModel.msg = "Code \(i + 1)"
            cellModel.textPlaceholder = "1-2 Bytes"
            cellModel.textFieldType = .hexCharOnly
            cellModel.textFieldValue = codeList[i]
            cellModel.maxLength = 4
            section1List.append(cellModel)
        }
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = pageProtocol?.pageTitle ?? ""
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
extension MKLoRaSwiftFilterByTofController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 1 {
            return 35.0
        }
        return 10.0
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44.0
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if section == 1 {
            let headerModel = MKSwiftFilterEditSectionHeaderViewModel()
            headerModel.index = 0
            headerModel.msg = "MFG Code"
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
extension MKLoRaSwiftFilterByTofController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        2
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
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前cell所在的index
extension MKLoRaSwiftFilterByTofController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            //MK-TOF
            pageProtocol?.isOn = isOn
            section0List[0].isOn = isOn
            return
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
/// textField内容发送改变时的回调事件
/// - Parameters:
///   - index: 当前cell所在的index
///   - textValue: 当前textField的值
extension MKLoRaSwiftFilterByTofController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index >= section1List.count {
            return
        }
        let cellModel = section1List[index]
        cellModel.textFieldValue = textValue
    }
}

// MARK: - MKSwiftFilterEditSectionHeaderViewDelegate
extension MKLoRaSwiftFilterByTofController: MKSwiftFilterEditSectionHeaderViewDelegate {

    /// 加号点击事件
    /// - Parameter index: 所在index
    public func mk_filterEditSectionHeaderView_addButtonPressed(index: Int) {
        if section1List.count >= 10 {
            view.showCentralToast("You can set up to 10 filters!")
            return
        }
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = section1List.count
        cellModel.msg = "Code \(section1List.count + 1)"
        cellModel.textPlaceholder = "1-2 Bytes"
        cellModel.textFieldType = .hexCharOnly
        cellModel.textFieldValue = ""
        cellModel.maxLength = 4
        section1List.append(cellModel)
        tableView.mk_reloadSection(1, with: .none)
    }

    /// 减号点击事件
    /// - Parameter index: 所在index
    public func mk_filterEditSectionHeaderView_subButtonPressed(index: Int) {
        if section1List.count == 0 {
            return
        }
        section1List.removeLast()
        tableView.mk_reloadSection(1, with: .none)
    }
}

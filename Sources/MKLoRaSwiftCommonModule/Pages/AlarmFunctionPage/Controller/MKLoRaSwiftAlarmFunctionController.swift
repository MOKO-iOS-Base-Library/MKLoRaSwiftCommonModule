//
//  MKLoRaSwiftAlarmFunctionController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftAlarmFunctionController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftAlarmFunctionPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextButtonCellModel] = []
    private var section1List: [MKLoRaSwiftAlarmFunctionCellModel] = []
    private var section2List: [MKSwiftNormalTextCellModel] = []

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

    // MARK: - sub page

    /// Alert Alarm Settings 子页，子类可覆写以替换为产品自己的实现
    open func alertAlarmSettingsController() -> MKLoRaSwiftAlertAlarmSettingsController {
        let vc = MKLoRaSwiftAlertAlarmSettingsController()
        vc.pageProtocol = pageProtocol?.alertAlarmSettingsProtocol
        return vc
    }

    /// SOS Alarm Settings 子页，子类可覆写以替换为产品自己的实现
    open func sosAlarmSettingsController() -> MKLoRaSwiftSosAlarmSettingsController {
        let vc = MKLoRaSwiftSosAlarmSettingsController()
        vc.pageProtocol = pageProtocol?.sosAlarmSettingsProtocol
        return vc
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
        loadSection2Datas()

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Alarm Type"
        cellModel.dataList = ["NO", "Alert", "SOS"]
        cellModel.dataListIndex = pageProtocol?.alarmType ?? 0
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKLoRaSwiftAlarmFunctionCellModel()
        cellModel.exitTime = pageProtocol?.exitTime ?? ""
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel1 = MKSwiftNormalTextCellModel()
        cellModel1.leftMsg = "Alert Alarm Settings"
        cellModel1.showRightIcon = true
        section2List.append(cellModel1)

        let cellModel2 = MKSwiftNormalTextCellModel()
        cellModel2.leftMsg = "SOS Alarm Settings"
        cellModel2.showRightIcon = true
        section2List.append(cellModel2)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Alarm Function"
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
extension MKLoRaSwiftAlarmFunctionController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44.0
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 2 && indexPath.row == 0 {
            // Alert Alarm Settings
            let vc = alertAlarmSettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 2 && indexPath.row == 1 {
            // SOS Alarm Settings
            let vc = sosAlarmSettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftAlarmFunctionController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        3
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            return section1List.count
        }
        if section == 2 {
            return section2List.count
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKLoRaSwiftAlarmFunctionCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }

        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = section2List[indexPath.row]
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
extension MKLoRaSwiftAlarmFunctionController: MKSwiftTextButtonCellDelegate {

    /// 右侧按钮点击触发的回调事件
    /// - Parameters:
    ///   - index: 当前cell所在的index
    ///   - dataListIndex: 点击按钮选中的dataList里面的index
    ///   - value: dataList[dataListIndex]
    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Alarm Type
            section0List[0].dataListIndex = dataListIndex
            pageProtocol?.alarmType = dataListIndex
            return
        }
    }
}

// MARK: - MKLoRaSwiftAlarmFunctionCellDelegate
extension MKLoRaSwiftAlarmFunctionController: MKLoRaSwiftAlarmFunctionCellDelegate {

    public func mk_loraModuleExitAlarmTypeChanged(_ value: String) {
        pageProtocol?.exitTime = value
        section1List[0].exitTime = value
    }
}

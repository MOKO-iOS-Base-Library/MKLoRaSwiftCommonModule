//
//  MKLoRaSwiftAlertAlarmSettingsController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftAlertAlarmSettingsController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftAlertAlarmSettingsPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextButtonCellModel] = []
    private var section1List: [MKSwiftTextSwitchCellModel] = []
    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveParamsToDevice()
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

    private func saveParamsToDevice() {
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

        for _ in 0..<2 {
            let headerModel = MKSwiftTableSectionLineHeaderModel()
            headerList.append(headerModel)
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel1 = MKSwiftTextButtonCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Trigger Mode"
        cellModel1.dataList = triggerModeDataList()
        cellModel1.dataListIndex = pageProtocol?.mode ?? 0
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftTextButtonCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Positioning Strategy"
        cellModel2.dataList = positioningStrategyDataList()
        cellModel2.dataListIndex = pageProtocol?.strategy ?? 0
        section0List.append(cellModel2)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Notify Event On Alert Start"
        cellModel1.isOn = pageProtocol?.start ?? false
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Notify Event On Alert End"
        cellModel2.isOn = pageProtocol?.end ?? false
        section1List.append(cellModel2)
    }

    // MARK: - trigger mode

    private func triggerModeDataList() -> [String] {
        if let list = pageProtocol?.triggerModeDataList, !list.isEmpty {
            return list
        }
        return ["Single Click", "Double Click", "Long Press 1s", "Long Press 2s", "Long Press 3s"]
    }

    // MARK: - positioning strategy

    private func positioningStrategyDataList() -> [String] {
        if let list = pageProtocol?.strategyDataList, !list.isEmpty {
            return list
        }
        return ["WIFI", "BLE", "GPS", "WIFI+GPS", "BLE+GPS", "WIFI+BLE", "WIFI+BLE+GPS"]
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Alert Alarm Settings"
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
extension MKLoRaSwiftAlertAlarmSettingsController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44.0
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 || section == 1 {
            return 10.0
        }
        return 0.0
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftAlertAlarmSettingsController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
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
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = section1List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
extension MKLoRaSwiftAlertAlarmSettingsController: MKSwiftTextButtonCellDelegate {

    /// 右侧按钮点击触发的回调事件
    /// - Parameters:
    ///   - index: 当前cell所在的index
    ///   - dataListIndex: 点击按钮选中的dataList里面的index
    ///   - value: dataList[dataListIndex]
    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Trigger Mode
            section0List[0].dataListIndex = dataListIndex
            pageProtocol?.mode = dataListIndex
            return
        }
        if index == 1 {
            // Positioning Strategy
            section0List[1].dataListIndex = dataListIndex
            pageProtocol?.strategy = dataListIndex
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
extension MKLoRaSwiftAlertAlarmSettingsController: MKSwiftTextSwitchCellDelegate {

    /// 开关状态发生改变了
    /// - Parameters:
    ///   - isOn: 当前开关状态
    ///   - index: 当前cell所在的index
    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Notify Event On Alert Start
            pageProtocol?.start = isOn
            section1List[0].isOn = isOn
            return
        }
        if index == 1 {
            // Notify Event On Alert End
            pageProtocol?.end = isOn
            section1List[1].isOn = isOn
            return
        }
    }
}

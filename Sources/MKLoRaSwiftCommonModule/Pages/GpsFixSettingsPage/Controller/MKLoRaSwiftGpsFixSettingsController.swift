//
//  MKLoRaSwiftGpsFixSettingsController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

/// GPS Fix Function Settings 页。
/// section2 的 Periodic/Timing/Motion Report Settings 三个入口由子类重写
/// tableView(_:didSelectRowAt:) 处理（各业务跳转的页面不同）。
public class MKLoRaSwiftGpsFixSettingsController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftGpsFixSettingsPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextButtonCellModel] = []   // GPS Fix Strategy

    private var section1List: [MKSwiftTextFieldCellModel] = []    // Positioning Timeout + PDOP

    private var section2List: [MKSwiftSettingTextCellModel] = []  // Report Settings 入口

    private var section3List: [MKSwiftTextSwitchCellModel] = []   // GPS Extreme Mode

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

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
        loadSection3Datas()

        for _ in 0..<4 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        var strategyList = pageProtocol?.gpsFixSettingsPageStrategyList() ?? []
        if strategyList.isEmpty {
            strategyList = ["No Report", "Periodic Report", "Timing Report", "Motion Report", "Report with BLE Payload"]
        }
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "GPS Fix Strategy"
        cellModel.dataListIndex = pageProtocol?.strategy ?? 0
        cellModel.dataList = strategyList
        cellModel.buttonLabelFont = MKFont.font(13)
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Positioning Timeout"
        cellModel1.textPlaceholder = "30 ~ 600"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.maxLength = 3
        cellModel1.unit = "s"
        cellModel1.textFieldValue = pageProtocol?.timeout ?? ""
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 1
        cellModel2.msg = "PDOP"
        cellModel2.textPlaceholder = "5 ~ 100"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.maxLength = 3
        cellModel2.unit = "x0.1"
        cellModel2.textFieldValue = pageProtocol?.pdop ?? ""
        section1List.append(cellModel2)
    }

    private func loadSection2Datas() {
        let cellModel1 = MKSwiftSettingTextCellModel()
        cellModel1.leftMsg = "Periodic Report Settings"
        section2List.append(cellModel1)

        let cellModel2 = MKSwiftSettingTextCellModel()
        cellModel2.leftMsg = "Timing Report Settings"
        section2List.append(cellModel2)

        let cellModel3 = MKSwiftSettingTextCellModel()
        cellModel3.leftMsg = "Motion Report Settings"
        section2List.append(cellModel3)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "GPS Extreme Mode"
        cellModel.isOn = pageProtocol?.gpsExtremeMode ?? false
        section3List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "GPS Fix Function Settings"
        if let titleFont = pageProtocol?.gpsFixSettingsPageNavTitleFont() {
            setNavTitleFont(titleFont)
        }
        rightButton.setImage(MKLoRaSwiftResource.icon(name: "mk_loraModule_loraDeviceMode_slotSaveIcon"), for: .normal)
        if let saveIcon = pageProtocol?.gpsFixSettingsPageSaveIcon() {
            rightButton.setImage(saveIcon, for: .normal)
        }
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftGpsFixSettingsController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 2 {
            return 0
        }
        return 10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        if section < headerList.count {
            header.headerModel = headerList[section]
        }
        return header
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard indexPath.section == 2 else { return }
        guard let vcList = pageProtocol?.gpsFixSettingsPageReportViewControllers() else { return }
        guard indexPath.row < vcList.count else { return }
        navigationController?.pushViewController(vcList[indexPath.row], animated: true)
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftGpsFixSettingsController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return section0List.count }
        if section == 1 { return section1List.count }
        if section == 2 { return section2List.count }
        if section == 3 { return section3List.count }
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
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKSwiftSettingTextCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            return cell
        }
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = section3List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
extension MKLoRaSwiftGpsFixSettingsController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // GPS Fix Strategy
            pageProtocol?.strategy = dataListIndex
            section0List[0].dataListIndex = dataListIndex
            return
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKLoRaSwiftGpsFixSettingsController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            // Positioning Timeout
            pageProtocol?.timeout = textValue
            section1List[0].textFieldValue = textValue
            return
        }
        if index == 1 {
            // PDOP
            pageProtocol?.pdop = textValue
            section1List[1].textFieldValue = textValue
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
extension MKLoRaSwiftGpsFixSettingsController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // GPS Extreme Mode
            pageProtocol?.gpsExtremeMode = isOn
            section3List[0].isOn = isOn
            return
        }
    }
}

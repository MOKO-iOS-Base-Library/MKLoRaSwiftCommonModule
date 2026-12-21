//
//  MKLoRaSwiftFilterByNanoController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftFilterByNanoController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftFilterByNanoPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextSwitchCellModel] = []
    private var section1List: [MKSwiftTextButtonCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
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
            self.view.showCentralToast("Setup succeed!")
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
        cellModel.msg = "NanoBeacon Info"
        cellModel.isOn = pageProtocol?.isOn ?? false
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftTextButtonCellModel()
        cellModel1.index = 0
        cellModel1.msg = "ADV Type"
        cellModel1.dataList = ["All", "Normal Adv Type", "Trigger Adv Type"]
        cellModel1.dataListIndex = pageProtocol?.advType ?? 0
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftTextButtonCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Trigger Status"
        cellModel2.dataList = ["All", "No Alarm", "Cut-off Alarm", "Button Alarm", "Button Alarm and Cut-off Alarm"]
        cellModel2.dataListIndex = pageProtocol?.triggerStatus ?? 0
        section1List.append(cellModel2)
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
extension MKLoRaSwiftFilterByNanoController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 44
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftFilterByNanoController: UITableViewDataSource {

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
        let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
        cell.dataModel = section1List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
extension MKLoRaSwiftFilterByNanoController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            pageProtocol?.isOn = isOn
            let cellModel = section0List[0]
            cellModel.isOn = isOn
            return
        }
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
extension MKLoRaSwiftFilterByNanoController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // ADV Type
            pageProtocol?.advType = dataListIndex
            let cellModel = section1List[0]
            cellModel.dataListIndex = dataListIndex
            return
        }
        if index == 1 {
            // Trigger Status
            pageProtocol?.triggerStatus = dataListIndex
            let cellModel = section1List[1]
            cellModel.dataListIndex = dataListIndex
            return
        }
    }
}

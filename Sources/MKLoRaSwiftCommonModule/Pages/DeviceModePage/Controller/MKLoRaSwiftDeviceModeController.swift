//
//  MKLoRaSwiftDeviceModeController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

/// Device Mode 页：上方为设备模式选择，下方为各模式设置页入口。
public class MKLoRaSwiftDeviceModeController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftDeviceModePageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextButtonCellModel] = []

    private var section1List: [MKSwiftNormalTextCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        readDataFromDevice()
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        pageProtocol?.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateDeviceMode(self.pageProtocol?.mode ?? 0)
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func saveWorkModeToDevice(_ mode: Int) {
        pageProtocol?.mode = mode
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        pageProtocol?.configData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateDeviceMode(mode)
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
            self.tableView.mk_reloadSection(0, with: .none)
        })
    }

    // MARK: - updateCellValues

    private func updateDeviceMode(_ mode: Int) {
        guard !section0List.isEmpty else { return }
        let cellModel = section0List[0]
        cellModel.dataListIndex = mode
        tableView.mk_reloadSection(0, with: .none)
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        tableView.reloadData()
    }

    private func loadSection0Datas() {
        var dataList = pageProtocol?.deviceModeDataList() ?? []
        if dataList.isEmpty {
            dataList = ["Standby Mode", "Timing Mode", "Periodic Mode", "Motion Mode"]
        }
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Device Mode"
        cellModel.dataList = dataList
        cellModel.dataListIndex = pageProtocol?.mode ?? 0
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        guard let titles = pageProtocol?.deviceModeSubPageTitles() else { return }
        for title in titles {
            let cellModel = MKSwiftNormalTextCellModel()
            cellModel.leftMsg = title
            cellModel.showRightIcon = true
            section1List.append(cellModel)
        }
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Device Mode"
        if let title = pageProtocol?.deviceModePageTitle(), MKValid.isStringValid(title) {
            defaultTitle = title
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
extension MKLoRaSwiftDeviceModeController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard indexPath.section == 1 else { return }
        guard let vcList = pageProtocol?.deviceModeSubPageViewControllers() else { return }
        guard indexPath.row < vcList.count else { return }
        navigationController?.pushViewController(vcList[indexPath.row], animated: true)
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftDeviceModeController: UITableViewDataSource {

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
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = section1List[indexPath.row]
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
extension MKLoRaSwiftDeviceModeController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Device Mode
            saveWorkModeToDevice(dataListIndex)
        }
    }
}

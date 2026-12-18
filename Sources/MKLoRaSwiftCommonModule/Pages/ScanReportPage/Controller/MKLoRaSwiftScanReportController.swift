//
//  MKLoRaSwiftScanReportController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftScanReportController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftScanReportPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextButtonCellModel] = []

    private var section1List: [MKSwiftSettingTextCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - private method

    private func childProtocol(row: Int) -> Any? {
        return pageProtocol?.scanReportPageChildProtocol(row: row)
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
            self.section0List[0].dataListIndex = self.pageProtocol?.strategy ?? 0
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            self.pageProtocol?.strategy = self.section0List[0].dataListIndex
            self.tableView.reloadData()
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()

        for _ in 0..<2 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Strategies Selection"
        cellModel.dataList = ["No Scan & No report", "Timing scan & Immediately report", "Periodic scan & Immediately report", "Scan always on & Periodic report", "Periodic scan & Periodic report", "Scan always on & Timing report", "Timing scan & Timing report", "Periodic scan & Timing report"]
        cellModel.dataListIndex = pageProtocol?.strategy ?? 0
        cellModel.buttonLabelFont = MKFont.font(12)
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftSettingTextCellModel()
        cellModel1.leftMsg = "Timing Scan & Immediately Report"
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftSettingTextCellModel()
        cellModel2.leftMsg = "Periodic Scan & Immediately Report"
        section1List.append(cellModel2)

        let cellModel3 = MKSwiftSettingTextCellModel()
        cellModel3.leftMsg = "Scan Always On & Periodic Report"
        section1List.append(cellModel3)

        let cellModel4 = MKSwiftSettingTextCellModel()
        cellModel4.leftMsg = "Periodic Scan & Periodic Report"
        section1List.append(cellModel4)

        let cellModel5 = MKSwiftSettingTextCellModel()
        cellModel5.leftMsg = "Scan Always On & Timing Report"
        section1List.append(cellModel5)

        let cellModel6 = MKSwiftSettingTextCellModel()
        cellModel6.leftMsg = "Timing Scan & Timing Report"
        section1List.append(cellModel6)

        let cellModel7 = MKSwiftSettingTextCellModel()
        cellModel7.leftMsg = "Periodic Scan & Timing Report"
        section1List.append(cellModel7)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Scan&Report Strategies"
        setNavTitleFont(MKFont.font(14))
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftScanReportController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 {
            return 10
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        header.headerModel = headerList[section]
        return header
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 1 && indexPath.row == 0 {
            // Timing Scan & Immediately Report
            let vc = MKLoRaSwiftTimingImmediatelyController()
            vc.pageProtocol = childProtocol(row: 0) as? MKLoRaSwiftTimingImmediatelyPageProtocol
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 1 && indexPath.row == 1 {
            // Periodic Scan & Immediately Report
            let vc = MKLoRaSwiftPeriodicImmediatelyController()
            vc.pageProtocol = childProtocol(row: 1) as? MKLoRaSwiftPeriodicImmediatelyPageProtocol
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 1 && indexPath.row == 2 {
            // Scan Always On & Periodic Report
            let vc = MKLoRaSwiftScanAlwaysController()
            vc.pageProtocol = childProtocol(row: 2) as? MKLoRaSwiftScanAlwaysPageProtocol
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 1 && indexPath.row == 3 {
            // Periodic Scan & Periodic Report
            let vc = MKLoRaSwiftPeriodicScanController()
            vc.pageProtocol = childProtocol(row: 3) as? MKLoRaSwiftPeriodicScanPageProtocol
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 1 && indexPath.row == 4 {
            // Scan Always On & Timing Report
            let vc = MKLoRaSwiftScanTimingController()
            vc.pageProtocol = childProtocol(row: 4) as? MKLoRaSwiftScanTimingPageProtocol
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 1 && indexPath.row == 5 {
            // Timing Scan & Timing Report
            let vc = MKLoRaSwiftTimingReportController()
            vc.pageProtocol = childProtocol(row: 5) as? MKLoRaSwiftTimingReportPageProtocol
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 1 && indexPath.row == 6 {
            // Periodic Scan & Timing Report
            let vc = MKLoRaSwiftPeriodicTimingController()
            vc.pageProtocol = childProtocol(row: 6) as? MKLoRaSwiftPeriodicTimingPageProtocol
            navigationController?.pushViewController(vc, animated: true)
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftScanReportController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        return headerList.count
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
        let cell = MKSwiftSettingTextCell.initCellWithTableView(tableView)
        cell.dataModel = section1List[indexPath.row]
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
extension MKLoRaSwiftScanReportController: MKSwiftTextButtonCellDelegate {

    /// 右侧按钮点击触发的回调事件
    /// - Parameters:
    ///   - index: 当前cell所在的index
    ///   - dataListIndex: 点击按钮选中的dataList里面的index
    ///   - value: dataList[dataListIndex]
    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Strategies Selection
            pageProtocol?.strategy = dataListIndex
            saveDataToDevice()
            return
        }
    }
}

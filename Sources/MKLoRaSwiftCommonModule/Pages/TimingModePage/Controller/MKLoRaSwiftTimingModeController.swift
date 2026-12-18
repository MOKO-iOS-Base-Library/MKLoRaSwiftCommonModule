//
//  MKLoRaSwiftTimingModeController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftTimingModeController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftTimingModePageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextButtonCellModel] = []

    private var section1List: [MKLoRaSwiftTimingModeAddCellModel] = []

    private var section2List: [MKLoRaSwiftReportTimePointCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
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
        var tempList: [MKLoRaSwiftTimingModeTimePointModel] = []
        for cellModel in section2List {
            let pointModel = MKLoRaSwiftTimingModeTimePointModel()
            pointModel.hour = cellModel.hour
            if cellModel.hour == 24 {
                pointModel.minuteGear = 0
            } else {
                pointModel.minuteGear = cellModel.timeSpace
            }
            tempList.append(pointModel)
        }
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        pageProtocol?.configData(pointList: tempList, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - private method

    /// 当有 cell 右侧的删除按钮出现时，不能触发点击事件
    ///
    /// - Returns: true 可点击，false 不可点击
    @discardableResult
    private func cellCanSelected() -> Bool {
        var canSelected = true
        for cell in tableView.visibleCells {
            guard let tempCell = cell as? MKLoRaSwiftReportTimePointCell else { continue }
            if tempCell.canReset() {
                tempCell.resetCellFrame()
                canSelected = false
            }
        }
        return canSelected
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        if hideStrategy {
            return
        }
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Positioning Strategy"
        cellModel.dataList = posStrategyDataList()
        cellModel.dataListIndex = pageProtocol?.strategy ?? 0
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKLoRaSwiftTimingModeAddCellModel()
        cellModel.msg = "Reporting Time Point"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let pointList = pageProtocol?.pointList ?? []
        for (i, tempModel) in pointList.enumerated() {
            let cellModel = MKLoRaSwiftReportTimePointCellModel()
            cellModel.index = i
            cellModel.msg = "Time Point \(i + 1)"
            cellModel.hour = tempModel.hour
            cellModel.timeSpace = tempModel.minuteGear
            section2List.append(cellModel)
        }
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Timing Mode"
        setNavTitleFont(MKFont.font(15))
        if let title = pageProtocol?.pageTitle, MKValid.isStringValid(title) {
            defaultTitle = title
        }
        rightButton.setImage(MKLoRaSwiftResource.icon(name: "mk_loraModule_loraDeviceMode_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }

    /// Positioning Strategy 下拉列表，可通过 protocol 的 strategyDataList 提供。
    private func posStrategyDataList() -> [String] {
        let list = pageProtocol?.strategyDataList ?? []
        if !list.isEmpty {
            return list
        }
        return ["BLE", "GPS", "BLE+GPS", "BLE*GPS"]
    }

    private var hideStrategy: Bool {
        pageProtocol?.hideStrategy ?? false
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftTimingModeController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return 44
        }
        if indexPath.section == 1 {
            return 30
        }
        return 38
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftTimingModeController: UITableViewDataSource {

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
        return section2List.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }

        if indexPath.section == 1 {
            let cell = MKLoRaSwiftTimingModeAddCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKLoRaSwiftReportTimePointCell.initCellWithTableView(tableView)
        if let minuteGearList = pageProtocol?.timePointMinuteGearList {
            cell.minuteGearList = minuteGearList
        }
        cell.dataModel = section2List[indexPath.row]
        cell.delegate = self
        cell.resetFlagForFrame()
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
/// 右侧按钮点击触发的回调事件
extension MKLoRaSwiftTimingModeController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Positioning Strategy
            section0List[0].dataListIndex = dataListIndex
            pageProtocol?.strategy = dataListIndex
            return
        }
    }
}

// MARK: - MKLoRaSwiftTimingModeAddCellDelegate
extension MKLoRaSwiftTimingModeController: MKLoRaSwiftTimingModeAddCellDelegate {

    public func mk_loraModuleAddButtonPressed() {
        let maxPointCount = (pageProtocol?.maxPointList ?? 0) > 0 ? (pageProtocol?.maxPointList ?? 0) : 10
        if section2List.count >= maxPointCount {
            // 最多 maxPointCount 组
            view.showCentralToast("You can set up to \(maxPointCount) time points!")
            return
        }
        let cellModel = MKLoRaSwiftReportTimePointCellModel()
        cellModel.index = section2List.count
        cellModel.msg = "Time Point \(section2List.count + 1)"
        cellModel.hour = 0
        cellModel.timeSpace = 0
        section2List.append(cellModel)

        tableView.mk_reloadSection(2, with: .none)
    }
}

// MARK: - MKLoRaSwiftReportTimePointCellDelegate
extension MKLoRaSwiftTimingModeController: MKLoRaSwiftReportTimePointCellDelegate {

    /// 删除
    public func mk_loraModuleCellDeleteButtonPressed(_ index: Int) {
        if index > section2List.count - 1 {
            return
        }
        section2List.remove(at: index)

        for (i, cellModel) in section2List.enumerated() {
            cellModel.index = i
            cellModel.msg = "Time Point \(i + 1)"
        }

        tableView.mk_reloadSection(2, with: .none)
    }

    /// 用户选择了 hour 事件
    public func mk_loraModuleHourButtonPressed(_ index: Int, hour: Int) {
        if !cellCanSelected() {
            return
        }
        guard let cellModel = section2List.mk_objectOrNil(at: index) else { return }
        cellModel.hour = hour
    }

    /// 用户选择了时间间隔事件
    public func mk_loraModuleTimeSpaceButtonPressed(_ index: Int, timeSpace: Int) {
        if !cellCanSelected() {
            return
        }
        guard let cellModel = section2List.mk_objectOrNil(at: index) else { return }
        cellModel.timeSpace = timeSpace
    }

    /// 重新设置 cell 的子控件位置，主要是删除按钮方面的处理
    public func mk_loraModuleCellResetFrame() {
        cellCanSelected()
    }

    /// cell 的点击事件，用来重置 cell 的布局
    public func mk_loraModuleCellTapAction() {
        cellCanSelected()
    }
}

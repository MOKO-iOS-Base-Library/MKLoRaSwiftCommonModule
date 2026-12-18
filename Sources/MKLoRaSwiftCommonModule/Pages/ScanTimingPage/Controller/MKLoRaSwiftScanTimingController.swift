//
//  MKLoRaSwiftScanTimingController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftScanTimingController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftScanTimingPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKLoRaSwiftTimingModeAddCellModel] = []

    private var section1List: [MKLoRaSwiftReportTimePointCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private var connectTimer: DispatchSourceTimer?

    private var cmdCount: Int = 0

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    deinit {
        connectTimer?.cancel()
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
            self.connectTimerRun()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func saveDataToDevice() {
        var tempList: [MKLoRaSwiftScanTimePointModel] = []
        for i in 0..<section1List.count {
            let cellModel = section1List[i]
            let pointModel = MKLoRaSwiftScanTimePointModel()
            pointModel.hour = cellModel.hour
            pointModel.minuteGear = cellModel.timeSpace
            tempList.append(pointModel)
        }
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        pageProtocol?.configData(pointList: tempList, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
            self.connectTimerRun()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - private method

    /// 当有cell右侧的删除按钮出现时，不能触发点击事件
    /// - Returns: true可点击，false不可点击
    private func cellCanSelected() -> Bool {
        var canSelected = true
        let arrCells = tableView.visibleCells
        for cell in arrCells {
            if let tempCell = cell as? MKLoRaSwiftReportTimePointCell {
                if tempCell.canReset() {
                    tempCell.resetCellFrame()
                    canSelected = false
                }
            }
        }
        return canSelected
    }

    public func connectTimerRun() {
        if let connectTimer = connectTimer {
            connectTimer.cancel()
        }
        cmdCount = 0
        let timer = DispatchSource.makeTimerSource(queue: DispatchQueue.global())
        // 开始时间
        timer.schedule(deadline: .now() + .seconds(150), repeating: .seconds(150))
        timer.setEventHandler { [weak self] in
            guard let self = self else { return }
            if self.cmdCount == 3 {
                self.connectTimer?.cancel()
                return
            }
            self.cmdCount += 1
            let recordTime = Int64(Date().timeIntervalSince1970)
            self.pageProtocol?.configDeviceTime(recordTime: recordTime, sucBlock: {}, failedBlock: { _ in })
        }
        connectTimer = timer
        timer.resume()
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
        let cellModel = MKLoRaSwiftTimingModeAddCellModel()
        cellModel.msg = "Report Time Point"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let pointList = pageProtocol?.pointList ?? []
        for i in 0..<pointList.count {
            let tempModel = pointList[i]
            let cellModel = MKLoRaSwiftReportTimePointCellModel()
            cellModel.index = i
            cellModel.msg = "Time Point \(i + 1)"
            cellModel.hour = tempModel.hour
            cellModel.timeSpace = tempModel.minuteGear
            section1List.append(cellModel)
        }
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Scan Always On & Timing Report"
        setNavTitleFont(MKFont.font(12))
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
extension MKLoRaSwiftScanTimingController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 30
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
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftScanTimingController: UITableViewDataSource {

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
            let cell = MKLoRaSwiftTimingModeAddCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKLoRaSwiftReportTimePointCell.initCellWithTableView(tableView)
        cell.minuteGearList = pageProtocol?.timePointMinuteGearList()
        cell.dataModel = section1List[indexPath.row]
        cell.delegate = self
        cell.resetFlagForFrame()
        return cell
    }
}

// MARK: - MKLoRaSwiftTimingModeAddCellDelegate
extension MKLoRaSwiftScanTimingController: MKLoRaSwiftTimingModeAddCellDelegate {

    public func mk_loraModuleAddButtonPressed() {
        if section1List.count >= 24 {
            // 最多10组
            view.showCentralToast("You can set up to 24 time points!")
            return
        }
        let cellModel = MKLoRaSwiftReportTimePointCellModel()
        cellModel.index = section1List.count
        cellModel.msg = "Time Point \(section1List.count + 1)"
        cellModel.hour = 0
        cellModel.timeSpace = 0
        section1List.append(cellModel)

        tableView.mk_reloadSection(1, with: .none)
    }
}

// MARK: - MKLoRaSwiftReportTimePointCellDelegate
extension MKLoRaSwiftScanTimingController: MKLoRaSwiftReportTimePointCellDelegate {

    /// 删除
    /// - Parameter index: 所在index
    public func mk_loraModuleCellDeleteButtonPressed(_ index: Int) {
        if index > section1List.count - 1 {
            return
        }
        section1List.remove(at: index)

        for i in 0..<section1List.count {
            let cellModel = section1List[i]
            cellModel.index = i
            cellModel.msg = "Time Point \(i + 1)"
        }

        tableView.mk_reloadSection(1, with: .none)
    }

    /// 用户选择了hour事件
    public func mk_loraModuleHourButtonPressed(_ index: Int, hour: Int) {
        if !cellCanSelected() {
            return
        }
        let cellModel = section1List[index]
        cellModel.hour = hour
    }

    /// 用户选择了时间间隔事件
    public func mk_loraModuleTimeSpaceButtonPressed(_ index: Int, timeSpace: Int) {
        if !cellCanSelected() {
            return
        }
        let cellModel = section1List[index]
        cellModel.timeSpace = timeSpace
    }

    /// 重新设置cell的子控件位置，主要是删除按钮方面的处理
    public func mk_loraModuleCellResetFrame() {
        _ = cellCanSelected()
    }

    /// cell的点击事件，用来重置cell的布局
    public func mk_loraModuleCellTapAction() {
        _ = cellCanSelected()
    }
}

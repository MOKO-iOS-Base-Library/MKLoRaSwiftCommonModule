//
//  MKLoRaSwiftBXPAccContentController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftBXPAccContentController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftBXPAccContentPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var dataList: [MKSwiftTextSwitchCellModel] = []

    private var section0List: [MKSwiftTextSwitchCellModel] = []

    private var section2List: [MKSwiftTextSwitchCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDatasFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - UITableViewDataSource

    private func showExtendedFields() -> Bool {
        pageProtocol?.contentPageShowExtendedFields() ?? false
    }

    private func dataListForSection(_ section: Int) -> [MKSwiftTextSwitchCellModel] {
        if !showExtendedFields() {
            return (section == 0) ? dataList : []
        }
        if section == 0 {
            return section0List
        }
        if section == 1 {
            return dataList
        }
        if section == 2 {
            return section2List
        }
        return []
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

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Tx Power"
        cellModel1.isOn = pageProtocol?.txPower ?? false
        dataList.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Ranging Data"
        cellModel2.isOn = pageProtocol?.rangingData ?? false
        dataList.append(cellModel2)

        let cellModel3 = MKSwiftTextSwitchCellModel()
        cellModel3.index = 2
        cellModel3.msg = "ADV Interval"
        cellModel3.isOn = pageProtocol?.advInterval ?? false
        dataList.append(cellModel3)

        let cellModel4 = MKSwiftTextSwitchCellModel()
        cellModel4.index = 3
        cellModel4.msg = "Sample Rate"
        cellModel4.isOn = pageProtocol?.sampleRate ?? false
        dataList.append(cellModel4)

        let cellModel5 = MKSwiftTextSwitchCellModel()
        cellModel5.index = 4
        cellModel5.msg = "Full Scale"
        cellModel5.isOn = pageProtocol?.fullScale ?? false
        dataList.append(cellModel5)

        let cellModel6 = MKSwiftTextSwitchCellModel()
        cellModel6.index = 5
        cellModel6.msg = "Motion Threshold"
        cellModel6.isOn = pageProtocol?.motionThreshold ?? false
        dataList.append(cellModel6)

        let cellModel7 = MKSwiftTextSwitchCellModel()
        cellModel7.index = 6
        cellModel7.msg = "3-axis Data"
        cellModel7.isOn = pageProtocol?.axisData ?? false
        dataList.append(cellModel7)

        let cellModel8 = MKSwiftTextSwitchCellModel()
        cellModel8.index = 7
        cellModel8.msg = "Battery Voltage"
        cellModel8.isOn = pageProtocol?.battery ?? false
        dataList.append(cellModel8)

        if showExtendedFields() {
            for cellModel in dataList {
                cellModel.index += 3
            }
            loadSection0Datas()
            loadSection2Datas()
            for _ in 0..<3 {
                let headerModel = MKSwiftTableSectionLineHeaderModel()
                headerList.append(headerModel)
            }
        }
        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "MAC Address"
        cellModel1.isOn = pageProtocol?.macAddress ?? false
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 1
        cellModel2.msg = "RSSI"
        cellModel2.isOn = pageProtocol?.rssi ?? false
        section0List.append(cellModel2)

        let cellModel3 = MKSwiftTextSwitchCellModel()
        cellModel3.index = 2
        cellModel3.msg = "Timestamp"
        cellModel3.isOn = pageProtocol?.timestamp ?? false
        section0List.append(cellModel3)
    }

    private func loadSection2Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = dataList.count + 3
        cellModel1.msg = "Raw data - Advertising"
        cellModel1.isOn = pageProtocol?.advertising ?? false
        section2List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = dataList.count + 4
        cellModel2.msg = "Raw data - Response"
        cellModel2.isOn = pageProtocol?.response ?? false
        section2List.append(cellModel2)
    }

    // MARK: - UI

    private func loadSubViews() {
        rightButton.setImage(MKLoRaSwiftResource.icon(name: "mk_loraModule_loraDeviceMode_slotSaveIcon"), for: .normal)
        defaultTitle = "BXP-ACC Content"
        setNavTitleFont(MKFont.font(15))
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftBXPAccContentController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        showExtendedFields() ? 10 : 0
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if !showExtendedFields() {
            return nil
        }
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftBXPAccContentController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        showExtendedFields() ? headerList.count : 1
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dataListForSection(section).count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        let list = dataListForSection(indexPath.section)
        cell.dataModel = list[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前cell所在的index
extension MKLoRaSwiftBXPAccContentController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        let extended = showExtendedFields()
        if extended && index == 0 {
            //MAC Address
            pageProtocol?.macAddress = isOn
            if section0List.count > 0 {
                section0List[0].isOn = isOn
            }
            return
        }
        if extended && index == 1 {
            //RSSI
            pageProtocol?.rssi = isOn
            if section0List.count > 1 {
                section0List[1].isOn = isOn
            }
            return
        }
        if extended && index == 2 {
            //Timestamp
            pageProtocol?.timestamp = isOn
            if section0List.count > 2 {
                section0List[2].isOn = isOn
            }
            return
        }
        if extended && index == dataList.count + 3 {
            //Raw data - Advertising
            pageProtocol?.advertising = isOn
            if section2List.count > 0 {
                section2List[0].isOn = isOn
            }
            return
        }
        if extended && index == dataList.count + 4 {
            //Raw data - Response
            pageProtocol?.response = isOn
            if section2List.count > 1 {
                section2List[1].isOn = isOn
            }
            return
        }
        let contentIndex = extended ? index - 3 : index
        if contentIndex < 0 || contentIndex >= dataList.count {
            return
        }
        if contentIndex == 0 {
            //Tx Power
            pageProtocol?.txPower = isOn
            dataList[contentIndex].isOn = isOn
            return
        }
        if contentIndex == 1 {
            //Ranging Data
            pageProtocol?.rangingData = isOn
            dataList[contentIndex].isOn = isOn
            return
        }
        if contentIndex == 2 {
            //ADV Interval
            pageProtocol?.advInterval = isOn
            dataList[contentIndex].isOn = isOn
            return
        }
        if contentIndex == 3 {
            //Sample Rate
            pageProtocol?.sampleRate = isOn
            dataList[contentIndex].isOn = isOn
            return
        }
        if contentIndex == 4 {
            //Full Scale
            pageProtocol?.fullScale = isOn
            dataList[contentIndex].isOn = isOn
            return
        }
        if contentIndex == 5 {
            //Motion Threshold
            pageProtocol?.motionThreshold = isOn
            dataList[contentIndex].isOn = isOn
            return
        }
        if contentIndex == 6 {
            //3-axis Data
            pageProtocol?.axisData = isOn
            dataList[contentIndex].isOn = isOn
            return
        }
        if contentIndex == 7 {
            //Battery Voltage
            pageProtocol?.battery = isOn
            dataList[contentIndex].isOn = isOn
            return
        }
    }
}

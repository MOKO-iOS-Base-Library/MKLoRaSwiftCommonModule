//
//  MKLoRaSwiftPayloadContentController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftPayloadContentController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftPayloadContentPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var dataList: [MKSwiftSettingTextCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()
    }

    // MARK: - private method

    private func showNanoBeacon() -> Bool {
        pageProtocol?.payloadContentPageShowNanoBeacon() ?? true
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        let cellModel1 = MKSwiftSettingTextCellModel()
        cellModel1.leftMsg = "iBeacon Content"
        dataList.append(cellModel1)

        let cellModel2 = MKSwiftSettingTextCellModel()
        cellModel2.leftMsg = "Eddystone-UID Content"
        dataList.append(cellModel2)

        let cellModel3 = MKSwiftSettingTextCellModel()
        cellModel3.leftMsg = "Eddystone-URL Content"
        dataList.append(cellModel3)

        let cellModel4 = MKSwiftSettingTextCellModel()
        cellModel4.leftMsg = "Eddystone-TLM Content"
        dataList.append(cellModel4)

        let cellModel5 = MKSwiftSettingTextCellModel()
        cellModel5.leftMsg = "BXP-iBeacon Content"
        dataList.append(cellModel5)

        let cellModel6 = MKSwiftSettingTextCellModel()
        cellModel6.leftMsg = "BXP-Device Info Content"
        dataList.append(cellModel6)

        let cellModel7 = MKSwiftSettingTextCellModel()
        cellModel7.leftMsg = "BXP-ACC Content"
        dataList.append(cellModel7)

        let cellModel8 = MKSwiftSettingTextCellModel()
        cellModel8.leftMsg = "BXP-T&H Content"
        dataList.append(cellModel8)

        let cellModel9 = MKSwiftSettingTextCellModel()
        cellModel9.leftMsg = "BXP-Button Content"
        dataList.append(cellModel9)

        let cellModel10 = MKSwiftSettingTextCellModel()
        cellModel10.leftMsg = "BXP-T&S Content"
        dataList.append(cellModel10)

        let cellModel11 = MKSwiftSettingTextCellModel()
        cellModel11.leftMsg = "BXP-TOF Content"
        dataList.append(cellModel11)

        let cellModel12 = MKSwiftSettingTextCellModel()
        cellModel12.leftMsg = "BXP-PIR Content"
        dataList.append(cellModel12)

        if showNanoBeacon() {
            let cellModel13 = MKSwiftSettingTextCellModel()
            cellModel13.leftMsg = "NanoBeacon Info"
            dataList.append(cellModel13)
        }

        let cellModel14 = MKSwiftSettingTextCellModel()
        cellModel14.leftMsg = "Other Type Content"
        dataList.append(cellModel14)

        for _ in 0..<1 {
            let headerModel = MKSwiftTableSectionLineHeaderModel()
            headerList.append(headerModel)
        }

        tableView.reloadData()
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Payload Content Selection"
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
extension MKLoRaSwiftPayloadContentController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        header.headerModel = headerList[section]
        return header
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section != 0 {
            return
        }
        var vc: UIViewController?
        switch indexPath.row {
        case 0:
            vc = pageProtocol?.beaconContentViewController()
        case 1:
            vc = pageProtocol?.uidContentViewController()
        case 2:
            vc = pageProtocol?.urlContentViewController()
        case 3:
            vc = pageProtocol?.tlmContentViewController()
        case 4:
            vc = pageProtocol?.bxpBeaconContentViewController()
        case 5:
            vc = pageProtocol?.bxpInfoContentViewController()
        case 6:
            vc = pageProtocol?.bxpAccContentViewController()
        case 7:
            vc = pageProtocol?.bxpTHContentViewController()
        case 8:
            vc = pageProtocol?.bxpButtonContentViewController()
        case 9:
            vc = pageProtocol?.bxpTagContentViewController()
        case 10:
            vc = pageProtocol?.tofContentViewController()
        case 11:
            vc = pageProtocol?.pirContentViewController()
        case 12:
            vc = showNanoBeacon() ? pageProtocol?.nanoBeaconContentViewController() : pageProtocol?.otherContentViewController()
        case 13:
            if showNanoBeacon() {
                vc = pageProtocol?.otherContentViewController()
            }
        default:
            break
        }
        guard let vc = vc else { return }
        navigationController?.pushViewController(vc, animated: true)
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftPayloadContentController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftSettingTextCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.row]
        return cell
    }
}

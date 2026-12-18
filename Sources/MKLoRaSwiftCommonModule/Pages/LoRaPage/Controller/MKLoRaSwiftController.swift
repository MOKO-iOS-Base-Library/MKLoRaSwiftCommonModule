//
//  MKLoRaSwiftController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var dataList: [MKSwiftNormalTextCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSections()
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        readDataFromDevice()
    }

    // MARK: - super method

    public override func leftButtonMethod() {
        if pageProtocol?.loraPageHandleLeftButtonTap(from: self) == true {
            return
        }
        super.leftButtonMethod()
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        pageProtocol?.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateCellValues()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func updateCellValues() {
        guard let pageProtocol = pageProtocol else { return }
        let cellModel1 = dataList[0]
        cellModel1.rightMsg = pageProtocol.networkStatus

        let cellModel2 = dataList[1]
        cellModel2.rightMsg = "\(pageProtocol.modem)/\(pageProtocol.region)/\(pageProtocol.classType)"

        tableView.reloadData()
    }

    // MARK: - loadSections

    private func loadSections() {
        let cellModel1 = MKSwiftNormalTextCellModel()
        cellModel1.leftMsg = "LoRaWAN Status"
        dataList.append(cellModel1)

        let cellModel2 = MKSwiftNormalTextCellModel()
        cellModel2.showRightIcon = true
        cellModel2.leftMsg = "Connection Settings"
        dataList.append(cellModel2)

        let cellModel3 = MKSwiftNormalTextCellModel()
        cellModel3.showRightIcon = true
        cellModel3.leftMsg = "Application Settings"
        dataList.append(cellModel3)

        tableView.reloadData()
    }

    // MARK: - Subclass Override

    open func pushToLoRaSettingPage() {
    }

    open func pushToLoRaApplicationPage() {
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "LoRa"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.row == 1 {
            if pageProtocol?.loraPagePushToLoRaSetting(from: self) == true {
                return
            }
            pushToLoRaSettingPage()
            return
        }
        if indexPath.row == 2 {
            if pageProtocol?.loraPagePushToLoRaApplication(from: self) == true {
                return
            }
            pushToLoRaApplicationPage()
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        1
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.row]
        return cell
    }
}

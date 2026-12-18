//
//  MKLoRaSwiftAuxiliaryController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftAuxiliaryController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftAuxiliaryPageProtocol?

    /// 行配置由业务方传入，点击行为在 tapHandler 中实现
    public private(set) var rows: [MKLoRaSwiftAuxiliaryRowModel] = []

    public init(rows: [MKLoRaSwiftAuxiliaryRowModel]) {
        super.init(nibName: nil, bundle: nil)
        self.rows = rows
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var dataList: [MKSwiftNormalTextCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        if let pageProtocol = pageProtocol {
            rows = pageProtocol.rows
        }
        loadSectionDatas()
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        for row in rows {
            let cellModel = MKSwiftNormalTextCellModel()
            cellModel.showRightIcon = true
            cellModel.leftMsg = row.title
            dataList.append(cellModel)
        }
        tableView.reloadData()
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Auxiliary Operation"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftAuxiliaryController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard indexPath.row < rows.count else { return }
        let row = rows[indexPath.row]
        row.tapHandler?(self)
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftAuxiliaryController: UITableViewDataSource {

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

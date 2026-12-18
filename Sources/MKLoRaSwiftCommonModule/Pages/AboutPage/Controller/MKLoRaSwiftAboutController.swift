//
//  MKLoRaSwiftAboutController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftAboutController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftAboutPageProtocol?

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
    }

    // MARK: - event method

    @objc private func openWebBrowser() {
        guard let url = URL(string: "https://www.mokosmart.com") else { return }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }

    // MARK: - ui

    private func loadSubViews() {
        defaultTitle = "ABOUT"
        rightButton.isHidden = true

        let aboutIcon = UIImageView()
        aboutIcon.image = pageProtocol?.aboutIcon ?? aboutIconImage()
        view.addSubview(aboutIcon)

        let appNameLabel = UILabel()
        appNameLabel.textColor = MKColor.defaultText
        appNameLabel.textAlignment = .center
        appNameLabel.font = MKFont.font(20)
        appNameLabel.text = pageProtocol?.appName
        view.addSubview(appNameLabel)

        let versionLabel = UILabel()
        versionLabel.textColor = MKColor.rgb(189, 189, 189)
        versionLabel.textAlignment = .center
        versionLabel.font = MKFont.font(16)
        versionLabel.text = pageProtocol?.appVersionLabel
        view.addSubview(versionLabel)

        let firmwareLabel = UILabel()
        firmwareLabel.textColor = MKColor.rgb(189, 189, 189)
        firmwareLabel.textAlignment = .center
        firmwareLabel.font = MKFont.font(16)
        firmwareLabel.text = pageProtocol?.firmwareLabel
        view.addSubview(firmwareLabel)

        let companyNameLabel = UILabel()
        companyNameLabel.textColor = MKColor.defaultText
        companyNameLabel.textAlignment = .center
        companyNameLabel.font = MKFont.font(16)
        companyNameLabel.text = "MOKO TECHNOLOGY LTD."
        view.addSubview(companyNameLabel)

        let companyNetLabel = UILabel()
        companyNetLabel.textAlignment = .center
        companyNetLabel.textColor = MKColor.navBar
        companyNetLabel.font = MKFont.font(16)
        companyNetLabel.text = "www.mokosmart.com"
        companyNetLabel.mk_addTapAction(target: self, selector: #selector(openWebBrowser))

        let lineView = UIView()
        lineView.backgroundColor = MKColor.rgb(3, 191, 234)
        companyNetLabel.addSubview(lineView)
        lineView.snp.makeConstraints { make in
            make.centerX.equalTo(companyNetLabel.snp.centerX)
            make.width.equalTo(155)
            make.bottom.equalToSuperview()
            make.height.equalTo(0.5)
        }
        view.addSubview(companyNetLabel)

        let bottomIcon = UIImageView()
        bottomIcon.isUserInteractionEnabled = true
        bottomIcon.image = pageProtocol?.bottomIcon ?? bottomIconImage()
        view.addSubview(bottomIcon)
        // 底部装饰图覆盖在网站链接之上，需将链接置于最上层，否则点击无响应
        view.bringSubviewToFront(companyNetLabel)

        aboutIcon.snp.makeConstraints { make in
            make.centerX.equalTo(view.snp.centerX)
            make.width.equalTo(110)
            make.top.equalTo(view).offset(MKLayout.topBarHeight + 40)
            make.height.equalTo(110)
        }
        appNameLabel.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(aboutIcon.snp.bottom).offset(17)
            make.height.equalTo(MKFont.font(20).lineHeight)
        }
        versionLabel.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(appNameLabel.snp.bottom).offset(17)
            make.height.equalTo(MKFont.font(16).lineHeight)
        }
        firmwareLabel.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(versionLabel.snp.bottom).offset(17)
            make.height.equalTo(MKFont.font(16).lineHeight)
        }
        companyNetLabel.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.bottom.equalTo(-60)
            make.height.equalTo(MKFont.font(16).lineHeight)
        }
        companyNameLabel.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.bottom.equalTo(companyNetLabel.snp.top).offset(-17)
            make.height.equalTo(MKFont.font(17).lineHeight)
        }
        bottomIcon.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
            make.height.equalTo(213)
        }
    }

    // MARK: - Subclass Override

    /// 子类 override 提供 App 图标
    open func aboutIconImage() -> UIImage? {
        nil
    }

    /// 子类 override 提供底部图标
    open func bottomIconImage() -> UIImage? {
        nil
    }
}

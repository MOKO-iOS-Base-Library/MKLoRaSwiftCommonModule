// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "MKLoRaSwiftCommonModule",
    platforms: [
        .iOS(.v18),
    ],
    products: [
        .library(
            name: "MKLoRaSwiftCommonModule",
            targets: ["MKLoRaSwiftCommonModule"]),
    ],
    dependencies: [
        .package(url: "https://github.com/SnapKit/SnapKit.git", .upToNextMajor(from: "5.6.0")),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKBaseSwiftModule.git", from: "1.1.2"),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKSwiftCustomUI.git", from: "1.0.9"),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKSwiftBleModule.git", from: "1.1.3"),
        .package(url: "https://github.com/nordicsemi/IOS-DFU-Library.git", from: "4.17.0"),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKDFUWapper.git", from: "1.0.6"),
        .package(url: "https://github.com/hackiftekhar/IQKeyboardManager.git", from: "6.5.9"),
    ],
    targets: [
        .target(
            name: "MKLoRaSwiftCommonModule",
            dependencies: [
                .product(name: "MKBaseSwiftModule", package: "MKBaseSwiftModule"),
                .product(name: "MKSwiftCustomUI", package: "MKSwiftCustomUI"),
                .product(name: "MKSwiftBleModule", package: "MKSwiftBleModule"),
                .product(name: "SnapKit", package: "SnapKit"),
                .product(name: "NordicDFU", package: "IOS-DFU-Library"),
                .product(name: "MKDFUWapper", package: "MKDFUWapper"),
                .product(name: "IQKeyboardManagerSwift", package: "IQKeyboardManager"),
            ],
            path: "Sources",
            resources: [.process("Assets")],
            swiftSettings: [
                .define("DEBUG", .when(configuration: .debug))
            ],
            linkerSettings: [
                .linkedLibrary("sqlite3"),
                .linkedFramework("UIKit"),
                .linkedFramework("CoreBluetooth")
            ]
        ),
    ],
    swiftLanguageModes: [.v5]
)

// swift-tools-version: 6.2

import Foundation
import PackageDescription

let packagedirectory = URL(
    fileURLWithPath: #filePath
).deletingLastPathComponent()

let infoPlistPath = packagedirectory.appendingPathComponent(
    "Support/Info.plist"
).path

let macOSInfoPlistPath = packagedirectory.appendingPathComponent(
    "Support/macos/Info.plist"
).path

let package = Package(
    name: "AgenticApplication",
    platforms: [
        .macOS(.v26),
    ],
    products: [
        .executable(
            name: "agentic",
            targets: [
                "AgenticCLI",
            ]
        ),
        // The macOS app: the same application, in SwiftUI.
        .executable(
            name: "AgenticMacOS",
            targets: [
                "AgenticMacOS",
            ]
        ),
        // The application definition, shared with the macOS app.
        .library(
            name: "AgenticApplication",
            targets: [
                "AgenticApplication",
            ]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/swift-agentic/Agentic.git",
            branch: "master"
        ),

        .package(
            url: "https://github.com/swift-agentic/AgenticProviders.git",
            branch: "master"
        ),
        .package(
            url: "https://github.com/swift-agentic/AgenticRuntime.git",
            branch: "master"
        ),
        .package(
            url: "https://github.com/swift-agentic/AgenticHost.git",
            branch: "master"
        ),
        .package(
            url: "https://github.com/swift-agentic/AgenticInterfaces.git",
            branch: "master"
        ),

        .package(
            url: "https://github.com/swift-lco/Milieu.git",
            branch: "master"
        ),
        .package(
            url: "https://github.com/lco-langs/Frame.git",
            branch: "master"
        ),

        // additional domains
        .package(
            url: "https://github.com/swift-sdk/UniFi.git",
            branch: "master"
        ),
        .package(
            url: "https://github.com/swift-lco/IO.git",
            branch: "master"
        ),
        .package(
            url: "https://github.com/swift-agentic/AgenticIO.git",
            branch: "master"
        ),
        .package(
            url: "https://github.com/swift-agentic/AgenticDomains.git",
            branch: "master"
        ),
        .package(
            url: "https://github.com/swift-agentic/AgenticMedia.git",
            branch: "master"
        ),
        .package(
            url: "https://github.com/swift-agentic/AgenticAccounting.git",
            branch: "master"
        ),
        .package(
            url: "https://github.com/swift-agentic/AgenticPDF.git",
            branch: "master"
        ),
        .package(
            url: "https://github.com/swift-tooling/Blueprint.git",
            branch: "master"
        ),
        .package(
            url: "https://github.com/swift-lco/Surface.git",
            branch: "master"
        ),
    ],
    targets: [
        .target(
            name: "AgenticApplication",
            dependencies: [
                // core lib
                .product(
                    name: "Agentic",
                    package: "Agentic"
                ),
                .product(
                    name: "Milieu",
                    package: "Milieu"
                ),

                // models
                .product(
                    name: "AgenticModels",
                    package: "Agentic"
                ),

                // runtime, host, tui
                .product(
                    name: "AgenticRuntime",
                    package: "AgenticRuntime"
                ),
                .product(
                    name: "AgenticHost",
                    package: "AgenticHost"
                ),
                .product(
                    name: "AgenticInterfaces",
                    package: "AgenticInterfaces"
                ),
                .product(name: "AgenticPresentation", package: "AgenticInterfaces"),
                // code explorer in conversations
                .product(name: "Blueprint", package: "Blueprint"),
                .product(name: "BlueprintViews", package: "Blueprint"),
                .product(name: "BlueprintTerminal", package: "Blueprint"),
                .product(name: "Surface", package: "Surface"),

                // domains
                // [core]
                .product(
                    name: "AgenticSessions",
                    package: "Agentic"
                ),
                .product(
                    name: "AgenticStandard",
                    package: "Agentic"
                ),
                .product(
                    name: "AgenticHarness",
                    package: "Agentic"
                ),
                .product(
                    name: "AgenticMath",
                    package: "Agentic"
                ),
                .product(
                    name: "AgenticBlueprint",
                    package: "Agentic"
                ),
                .product(
                    name: "AgenticAssertions",
                    package: "Agentic"
                ),
                .product(
                    name: "AgenticTasks",
                    package: "Agentic"
                ),
                .product(
                    name: "AgenticIntents",
                    package: "Agentic"
                ),
                .product(
                    name: "AgenticLoa",
                    package: "Agentic"
                ),
                // [repositories]
                .product(
                    name: "AgenticIO",
                    package: "AgenticIO"
                ),
                .product(
                    name: "AgenticGit",
                    package: "AgenticDomains"
                ),
                .product(
                    name: "AgenticSwift",
                    package: "AgenticDomains"
                ),
                .product(
                    name: "AgenticWeb",
                    package: "AgenticDomains"
                ),
                .product(
                    name: "AgenticAppleServices",
                    package: "AgenticDomains"
                ),
                // ---
                .product(
                    name: "AgenticUniFi",
                    package: "AgenticDomains"
                ),
                .product(
                    name: "UniFi",
                    package: "UniFi"
                ),
                .product(
                    name: "UniFiPlanning",
                    package: "UniFi"
                ),
                // ---
                .product(
                    name: "AgenticProcesses",
                    package: "AgenticDomains"
                ),
                .product(
                    name: "AgenticDevelopment",
                    package: "AgenticDomains"
                ),
                .product(
                    name: "AgenticGeneral",
                    package: "AgenticDomains"
                ),
                .product(
                    name: "AgenticBusiness",
                    package: "AgenticDomains"
                ),
                .product(
                    name: "AgenticScheduling",
                    package: "AgenticDomains"
                ),
                .product(
                    name: "AgenticMail",
                    package: "AgenticDomains"
                ),
                .product(
                    name: "AgenticFrame",
                    package: "Agentic"
                ),
                .product(
                    name: "AgenticConfiguration",
                    package: "Agentic"
                ),
                .product(
                    name: "AgenticContext",
                    package: "Agentic"
                ),
                .product(
                    name: "AgenticSensitivity",
                    package: "Agentic"
                ),
                .product(
                    name: "IO",
                    package: "IO"
                ),
                .product(
                    name: "Frame",
                    package: "Frame"
                ),
                .product(
                    name: "AgenticMedia",
                    package: "AgenticMedia"
                ),
                .product(
                    name: "AgenticMediaApple",
                    package: "AgenticMedia"
                ),
                .product(
                    name: "AgenticAccounting",
                    package: "AgenticAccounting"
                ),

                // model providers and gateways
                .product(
                    name: "AgenticApple",
                    package: "AgenticProviders"
                ),
                .product(
                    name: "AgenticAWS",
                    package: "AgenticProviders"
                ),
                .product(
                    name: "AgenticOllama",
                    package: "AgenticProviders"
                ),
                .product(
                    name: "AgenticHYAI",
                    package: "AgenticProviders"
                ),
                .product(
                    name: "AgenticOpenAI",
                    package: "AgenticProviders"
                ),
                .product(
                    name: "AgenticAnthropic",
                    package: "AgenticProviders"
                ),
            ]
        ),
        .executableTarget(
            name: "AgenticCLI",
            dependencies: [
                "AgenticApplication",
                .product(
                    name: "Agentic",
                    package: "Agentic"
                ),
                .product(
                    name: "AgenticTUI",
                    package: "AgenticHost"
                ),
            ],
            linkerSettings: [
                .unsafeFlags(
                    [
                        "-Xlinker", "-sectcreate",
                        "-Xlinker", "__TEXT",
                        "-Xlinker", "__info_plist",
                        "-Xlinker", infoPlistPath,
                        // libltc (Timecode, through AgenticMedia) from Homebrew's static archive,
                        // the unused dylib dropped: Macs without Homebrew's libltc run it
                        "/opt/homebrew/opt/libltc/lib/libltc.a",
                        "-Xlinker", "-dead_strip_dylibs",
                    ]
                ),
            ]
        ),
        // Builds with CommandLineTools while its views avoid SwiftUI macros
        // (`@State` needs Xcode's plugin; ViewPrimitives' `StoredState` does not).
        .executableTarget(
            name: "AgenticMacOS",
            dependencies: [
                "AgenticApplication",
                .product(
                    name: "AgenticRuntime",
                    package: "AgenticRuntime"
                ),
                .product(
                    name: "AgenticHost",
                    package: "AgenticHost"
                ),
                .product(
                    name: "AgenticMacUI",
                    package: "AgenticHost"
                ),
            ],
            linkerSettings: [
                .unsafeFlags(
                    [
                        "-Xlinker", "-sectcreate",
                        "-Xlinker", "__TEXT",
                        "-Xlinker", "__info_plist",
                        "-Xlinker", macOSInfoPlistPath,
                        // libltc (Timecode, through AgenticMedia) from Homebrew's static archive,
                        // the unused dylib dropped: Macs without Homebrew's libltc run it
                        "/opt/homebrew/opt/libltc/lib/libltc.a",
                        "-Xlinker", "-dead_strip_dylibs",
                    ]
                ),
            ]
        ),
    ]
)

for target in package.targets {
    switch target.type {
    case .regular, .executable, .test, .macro:
        var settings = target.swiftSettings ?? []

        settings.append(
            .treatAllWarnings(as: .error)
        )

        settings.append(
            .unsafeFlags(
                [
                    "-continue-building-after-errors"
                ]
            )
        )

        target.swiftSettings = settings

    case .plugin, .system, .binary:
        break

    @unknown default:
        break
    }
}

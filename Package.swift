// swift-tools-version: 5.9
// ═══════════════════════════════════════════════════════════
// Package.swift — конфигурация Swift Package Manager (SPM)
// ═══════════════════════════════════════════════════════════
// SPM — система сборки Swift. Этот файл описывает проект.

import PackageDescription

let package = Package(
    name: "SpaceQuest",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "SpaceQuest",
            path: "Sources/SpaceQuest"
        )
    ]
)

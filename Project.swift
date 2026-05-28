import ProjectDescription

let projectName = "SwiftFilament3D"

let filamentFrameworks: [String] = [
    "libabseil",
    "libbackend",
    "libbasis_transcoder",
    "libcamutils",
    "libcivetweb",
    "libdracodec",
    "libfilabridge",
    "libfilaflat",
    "libfilamat",
    "libfilament-generatePrefilterMipmap",
    "libfilament-iblprefilter",
    "libfilament",
    "libfilameshio",
    "libgeometry",
    "libgltfio_core",
    "libibl-lite",
    "libibl",
    "libimage",
    "libimagediff",
    "libimageio-lite",
    "libktxreader",
    "libmeshoptimizer",
    "libmikktspace",
    "libperfetto",
    "libshaders",
    "libsmol-v",
    "libstb",
    "libuberarchive",
    "libuberzlib",
    "libutils",
    "libviewer",
    "libzstd"
]

let dependencies: [TargetDependency] = filamentFrameworks.map { name in
    .xcframework(path: .relativeToRoot("ThirdParty/Filament/filament/lib/\(name).xcframework"))
}

let project = Project(
    name: projectName,
    targets: [
        .target(
            name: projectName,
            destinations: .iOS,
            product: .app,
            bundleId: "com.trungnguyen.swiftfilament3d",
            infoPlist: .default,
            sources: ["Sources/**", "Core/src/**"],
            resources: ["Core/materials/*.filamat"],
            dependencies: dependencies,
            settings: .settings(
                base: [
                    "HEADER_SEARCH_PATHS": [
                        "$(SRCROOT)/ThirdParty/Filament/filament/include",
                        "$(SRCROOT)/Core/src"
                    ],
                    "OTHER_CPLUSPLUSFLAGS": [
                        "-std=c++20"
                    ],
                    "SWIFT_OBJC_BRIDGING_HEADER": "$(SRCROOT)/Sources/FilamentBridge/BridgingHeader.h"
                ]
            )
        )
    ]
)

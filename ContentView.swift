
import SwiftUI
import UIKit
import Darwin

struct DeviceInfo {
    let name: String
    let identifier: String
    let ios: String
    let build: String
    let ane: String

    static func read() -> DeviceInfo {
        func systemValue(_ key: String) -> String {
            var size = 0

            guard sysctlbyname(key, nil, &size, nil, 0) == 0,
                  size > 0 else {
                return "Unknown"
            }

            var buffer = [CChar](repeating: 0, count: size)

            guard sysctlbyname(key, &buffer, &size, nil, 0) == 0 else {
                return "Unknown"
            }

            return String(cString: buffer)
        }

        let identifier = systemValue("hw.machine")
        let build = systemValue("kern.osversion")

        let names: [String: String] = [
            "iPhone12,1": "iPhone 11",
            "iPhone12,3": "iPhone 11 Pro",
            "iPhone12,8": "iPhone SE (2nd gen)",
            "iPhone17,1": "iPhone 16 Pro",
            "iPhone19,2": "iPhone 18 Pro",
            "iPad16,1": "iPad mini (A17 Pro)",
            "iPhone19,4": "iPhone Duo"
        ]

        return DeviceInfo(
            name: names[identifier] ?? UIDevice.current.model,
            identifier: identifier,
            ios: UIDevice.current.systemVersion,
            build: build,
            ane: "Not publicly exposed"
        )
    }
}

struct TerminusProfile {
    let identifier: String
    let version: String
    let build: String

    static let profiles = [
        TerminusProfile(
            identifier: "iPhone12,1",
            version: "27.2.1",
            build: "24B156"
        ),
        TerminusProfile(
            identifier: "iPhone12,3",
            version: "27.2.1",
            build: "24B156"
        ),
        TerminusProfile(
            identifier: "iPhone12,8",
            version: "27.0.1",
            build: "24A446"
        ),
        TerminusProfile(
            identifier: "iPhone12,8",
            version: "27.2.1",
            build: "24B156"
        ),
        TerminusProfile(
            identifier: "iPad16,1",
            version: "27.2.1",
            build: "24B156"
        ),
        TerminusProfile(
            identifier: "iPhone19,2",
            version: "27.0.1",
            build: "24A446"
        ),
        TerminusProfile(
            identifier: "iPhone19,4",
            version: "27.1",
            build: "24A94425"
        )
    ]
}

struct ContentView: View {
    @State private var device = DeviceInfo.read()
    @State private var showLogs = false

    private var compatible: Bool {
        TerminusProfile.profiles.contains {
            $0.identifier == device.identifier &&
            $0.version == device.ios &&
            $0.build == device.build
        }
    }

    private var statusColor: Color {
        compatible ? .green : .orange
    }

    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.045, blue: 0.075)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {

                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("SAM")
                                .font(.system(size: 13, weight: .bold))
                                .tracking(5)
                                .foregroundStyle(.cyan)

                            Text("Terminus")
                                .font(.system(size: 34, weight: .bold))
                                .foregroundStyle(.white)
                        }

                        Spacer()

                        Image(systemName: "cpu")
                            .font(.system(size: 28))
                            .foregroundStyle(.cyan)
                            .padding(15)
                            .background(.white.opacity(0.07))
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("DEVICE STATUS")
                            .font(.caption.bold())
                            .tracking(2)
                            .foregroundStyle(.gray)

                        HStack {
                            VStack(alignment: .leading, spacing: 7) {
                                Text(device.name)
                                    .font(.title2.bold())
                                    .foregroundStyle(.white)

                                Text(device.identifier)
                                    .font(.system(.caption, design: .monospaced))
                                    .foregroundStyle(.gray)
                            }

                            Spacer()

                            Image(systemName: "iphone")
                                .font(.system(size: 42))
                                .foregroundStyle(.cyan)
                        }

                        Divider()
                            .overlay(.white.opacity(0.1))

                        infoRow("iOS Version", device.ios)
                        infoRow("Build Number", device.build)
                        infoRow("Architecture", "ARM64 / \(device.identifier)")
                        infoRow("ANE", device.ane)
                    }
                    .padding(20)
                    .background(.white.opacity(0.055))
                    .clipShape(RoundedRectangle(cornerRadius: 22))

                    VStack(alignment: .leading, spacing: 14) {
                        Text("COMPATIBILITY")
                            .font(.caption.bold())
                            .tracking(2)
                            .foregroundStyle(.gray)

                        HStack(spacing: 12) {
                            Image(systemName: compatible
                                  ? "checkmark.circle.fill"
                                  : "exclamationmark.circle.fill")
                                .font(.system(size: 27))
                                .foregroundStyle(statusColor)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(compatible
                                     ? "Listed profile"
                                     : "No matching profile")
                                    .font(.headline)
                                    .foregroundStyle(.white)

                                Text(compatible
                                     ? "Exact device/build pair found."
                                     : "This device/build is not in the published test list.")
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                            }
                        }

                        Text("This is a profile lookup, not an exploit test.")
                            .font(.caption2)
                            .foregroundStyle(.gray)
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.055))
                    .clipShape(RoundedRectangle(cornerRadius: 22))

                    VStack(alignment: .leading, spacing: 14) {
                        Text("SYSTEM MODULES")
                            .font(.caption.bold())
                            .tracking(2)
                            .foregroundStyle(.gray)

                        moduleRow("Device detection", "Active", true)
                        moduleRow("Build identification", "Active", true)
                        moduleRow("ANE diagnostics", "Limited API", false)
                        moduleRow("Kernel access", "Not implemented", false)
                        moduleRow("SpringBoard", "Not implemented", false)
                    }
                    .padding(20)
                    .background(.white.opacity(0.055))
                    .clipShape(RoundedRectangle(cornerRadius: 22))

                    Button {
                        device = DeviceInfo.read()
                    } label: {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                            Text("Refresh diagnostics")
                        }
                        .font(.headline)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.cyan)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    Button {
                        showLogs.toggle()
                    } label: {
                        HStack {
                            Image(systemName: "terminal")
                            Text("System information")
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .foregroundStyle(.white)
                        .padding(16)
                        .background(.white.opacity(0.055))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    if showLogs {
                        VStack(alignment: .leading, spacing: 9) {
                            Text("TERMINAL")
                                .foregroundStyle(.cyan)
                                .font(.caption.bold())

                            Text("""
                            SamTerminus v1.0
                            --------------------
                            Device: \(device.identifier)
                            iOS: \(device.ios)
                            Build: \(device.build)
                            ANE: \(device.ane)
                            Profile: \(compatible ? "MATCH" : "NO MATCH")
                            --------------------
                            Diagnostic complete.
                            """)
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(.green)
                            .textSelection(.enabled)
                        }
                        .padding(18)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.black)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    Text("SAMTERMINUS • 2026")
                        .font(.caption2)
                        .tracking(3)
                        .foregroundStyle(.gray)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 10)
                }
                .padding(20)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.gray)

            Spacer()

            Text(value)
                .foregroundStyle(.white)
                .font(.system(.subheadline, design: .monospaced))
        }
        .font(.subheadline)
    }

    private func moduleRow(
        _ title: String,
        _ status: String,
        _ active: Bool
    ) -> some View {
        HStack {
            Circle()
                .fill(active ? Color.green : Color.orange)
                .frame(width: 8, height: 8)

            Text(title)
                .foregroundStyle(.white)

            Spacer()

            Text(status)
                .foregroundStyle(.gray)
                .font(.caption)
        }
    }
}

#Preview {
    ContentView()
}

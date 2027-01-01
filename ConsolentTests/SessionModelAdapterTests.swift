import XCTest
@testable import Consolent

final class SessionModelAdapterTests: XCTestCase {
    func testEachCLIUsesTheSelectedModelWithoutChangingOtherArguments() throws {
        let model = try XCTUnwrap(CLIModel(rawValue: "team/demo-v2:latest"))
        for type in CLIType.allCases {
            let adapter = type.createAdapter()
            for approve in [false, true] {
                let base = adapter.buildCommand(binaryPath: "tool", args: [], autoApprove: approve)
                let command = adapter.buildCommand(binaryPath: "tool", args: ["--verbose"], autoApprove: approve, model: model)
                XCTAssertEqual(command, base + " --model 'team/demo-v2:latest' --verbose")
                XCTAssertEqual(adapter.buildCommand(binaryPath: "tool", args: ["--verbose"], autoApprove: approve, model: nil),
                               base + " --verbose")
            }
        }
    }

    func testModelIsOneStringInJSON() throws {
        let data = Data(#""opus[1m]""#.utf8)
        let model = try JSONDecoder().decode(CLIModel.self, from: data)
        XCTAssertEqual(model.rawValue, "opus[1m]")
        XCTAssertEqual(try JSONEncoder().encode(model), data)
        for invalid in ["", " ", "-option", "two words", "a'b", "a\nb"] {
            let data = try JSONEncoder().encode(invalid)
            XCTAssertThrowsError(try JSONDecoder().decode(CLIModel.self, from: data))
        }
    }

    func testManualModelOptions() {
        for flag in ["--model", "-m", "--model=demo", "-m=demo", "--model demo", "--verbose -m demo"] {
            XCTAssertTrue(CLIModel.hasModelOption(in: ["--verbose", flag]))
        }
        XCTAssertFalse(CLIModel.hasModelOption(in: ["--verbose", "--model-cache"]))
    }
}

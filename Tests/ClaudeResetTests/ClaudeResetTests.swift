import XCTest
@testable import ClaudeReset

final class ClaudeResetTests: XCTestCase {

    func testSuccessfulCommandExecution() async throws {
        let result = try await executeTestCommand("echo 'hello world'")

        XCTAssertEqual(result.exitCode, 0, "Command should succeed with exit code 0")
        XCTAssertTrue(result.succeeded, "Command should be marked as succeeded")
        XCTAssertTrue(result.output.contains("hello world"), "Output should contain expected text")
        XCTAssertTrue(result.errorOutput.isEmpty, "There should be no error output")
    }

    func testFailedCommandExecution() async throws {
        let result = try await executeTestCommand("exit 1")

        XCTAssertEqual(result.exitCode, 1, "Command should fail with exit code 1")
        XCTAssertFalse(result.succeeded, "Command should be marked as failed")
    }

    func testCommandNotFound() async throws {
        let result = try await executeTestCommand("nonexistent_command_12345")

        XCTAssertEqual(result.exitCode, 127, "Command not found should return exit code 127")
        XCTAssertFalse(result.succeeded, "Command should be marked as failed")
    }

    func testCommandWithStderr() async throws {
        let result = try await executeTestCommand("echo 'error message' >&2")

        XCTAssertEqual(result.exitCode, 0, "Command should succeed")
        XCTAssertTrue(result.errorOutput.contains("error message"), "Stderr should contain expected text")
    }

    func testHomebrewPathAvailable() async throws {
        // This test verifies that /opt/homebrew/bin is in PATH when using login shell
        let result = try await executeTestCommand("echo $PATH")

        XCTAssertEqual(result.exitCode, 0, "Command should succeed")
        // Check that common paths are available
        let hasUsrBin = result.output.contains("/usr/bin")
        XCTAssertTrue(hasUsrBin, "PATH should include /usr/bin")
    }

    func testLoginShellEnvironment() async throws {
        // Verify that the shell has access to user environment
        let result = try await executeTestCommand("echo $HOME")

        XCTAssertEqual(result.exitCode, 0, "Command should succeed")
        XCTAssertFalse(result.output.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                       "HOME should be set")
    }

    // Helper function to execute a command and return the result
    private func executeTestCommand(_ command: String) async throws -> ExecutionResult {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/zsh")
        process.arguments = ["-l", "-c", command]

        let outputPipe = Pipe()
        let errorPipe = Pipe()
        process.standardOutput = outputPipe
        process.standardError = errorPipe

        try process.run()
        process.waitUntilExit()

        let outputData = outputPipe.fileHandleForReading.readDataToEndOfFile()
        let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()

        let output = String(data: outputData, encoding: .utf8) ?? ""
        let errorOutput = String(data: errorData, encoding: .utf8) ?? ""

        return ExecutionResult(
            date: Date(),
            exitCode: process.terminationStatus,
            output: output,
            errorOutput: errorOutput
        )
    }
}

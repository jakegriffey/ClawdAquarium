import Foundation

/// ClawdGateway — CLI bridge between Claude Code hooks and ClawdAquarium.app
/// Reads permission JSON from stdin, POSTs to the app, blocks for response, writes to stdout.

let serverPort: UInt16 = 19847
let serverHost = "http://localhost:\(serverPort)"
let timeout: TimeInterval = 600 // 10 minutes, matches Claude Code hook timeout

// MARK: - Read stdin

func readStdin() -> Data? {
    var input = Data()
    let bufferSize = 65536
    let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: bufferSize)
    defer { buffer.deallocate() }

    while true {
        let bytesRead = fread(buffer, 1, bufferSize, stdin)
        if bytesRead == 0 { break }
        input.append(buffer, count: bytesRead)
    }

    return input.isEmpty ? nil : input
}

// MARK: - HTTP POST

func postPermission(body: Data) -> Data? {
    guard let url = URL(string: "\(serverHost)/permission") else {
        fputs("[clawd-gateway] Invalid URL\n", stderr)
        return nil
    }

    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.httpBody = body
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.timeoutInterval = timeout

    let semaphore = DispatchSemaphore(value: 0)
    var responseData: Data?
    var responseError: Error?

    let task = URLSession.shared.dataTask(with: request) { data, response, error in
        responseData = data
        responseError = error
        semaphore.signal()
    }
    task.resume()
    semaphore.wait()

    if let error = responseError {
        fputs("[clawd-gateway] Request error: \(error.localizedDescription)\n", stderr)
        return nil
    }

    return responseData
}

// MARK: - Health check

func isAppRunning() -> Bool {
    guard let url = URL(string: "\(serverHost)/health") else { return false }
    var request = URLRequest(url: url)
    request.timeoutInterval = 2

    let semaphore = DispatchSemaphore(value: 0)
    var isHealthy = false

    let task = URLSession.shared.dataTask(with: request) { _, response, _ in
        if let http = response as? HTTPURLResponse, http.statusCode == 200 {
            isHealthy = true
        }
        semaphore.signal()
    }
    task.resume()
    semaphore.wait()

    return isHealthy
}

// MARK: - Main

guard let inputData = readStdin() else {
    fputs("[clawd-gateway] No input received on stdin\n", stderr)
    // Exit cleanly with empty output — Claude Code will show its normal prompt
    exit(0)
}

// Check if app is running
guard isAppRunning() else {
    fputs("[clawd-gateway] ClawdAquarium is not running, passing through\n", stderr)
    // Exit cleanly — Claude Code will show its normal prompt
    exit(0)
}

// POST to app and wait for response
if let responseData = postPermission(body: inputData) {
    // Write response to stdout
    FileHandle.standardOutput.write(responseData)
    exit(0)
} else {
    fputs("[clawd-gateway] Failed to get response from ClawdAquarium\n", stderr)
    // Exit cleanly — Claude Code will show its normal prompt
    exit(0)
}

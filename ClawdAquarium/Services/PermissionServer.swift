import Foundation
import Network
import Combine

/// Local HTTP server that receives permission requests from clawd-gateway
final class PermissionServer: ObservableObject {
    @Published var pendingRequests: [PermissionRequest] = []

    private var listener: NWListener?
    private var connections: [UUID: NWConnection] = [:]
    private var pendingContinuations: [UUID: NWConnection] = [:]
    private let port: UInt16
    private let queue = DispatchQueue(label: "com.clawdaquarium.server")

    init(port: UInt16 = 19847) {
        self.port = port
    }

    func start() {
        do {
            let params = NWParameters.tcp
            params.allowLocalEndpointReuse = true
            listener = try NWListener(using: params, on: NWEndpoint.Port(rawValue: port)!)
        } catch {
            print("[PermissionServer] Failed to create listener: \(error)")
            return
        }

        listener?.newConnectionHandler = { [weak self] connection in
            self?.handleConnection(connection)
        }

        listener?.stateUpdateHandler = { state in
            switch state {
            case .ready:
                print("[PermissionServer] Listening on port \(self.port)")
            case .failed(let error):
                print("[PermissionServer] Listener failed: \(error)")
            default:
                break
            }
        }

        listener?.start(queue: queue)
    }

    func stop() {
        listener?.cancel()
        listener = nil
        for (_, conn) in connections {
            conn.cancel()
        }
        connections.removeAll()
        pendingContinuations.removeAll()
    }

    /// Send response for a specific permission request
    func respond(to requestId: UUID, approved: Bool) {
        queue.async { [weak self] in
            guard let self,
                  let connection = self.pendingContinuations.removeValue(forKey: requestId) else {
                print("[PermissionServer] No pending connection for request \(requestId)")
                return
            }

            let response = approved ? PermissionResponse.allow() : PermissionResponse.deny()
            self.sendHTTPResponse(connection: connection, response: response)

            DispatchQueue.main.async {
                self.pendingRequests.removeAll { $0.id == requestId }
            }
        }
    }

    // MARK: - Private

    private func handleConnection(_ connection: NWConnection) {
        connection.start(queue: queue)
        receiveHTTPRequest(connection: connection)
    }

    private func receiveHTTPRequest(connection: NWConnection) {
        connection.receive(minimumIncompleteLength: 1, maximumLength: 65536) { [weak self] data, _, isComplete, error in
            guard let self, let data else {
                if let error { print("[PermissionServer] Receive error: \(error)") }
                connection.cancel()
                return
            }

            guard let raw = String(data: data, encoding: .utf8) else {
                connection.cancel()
                return
            }

            // Parse HTTP request
            let lines = raw.components(separatedBy: "\r\n")
            guard let requestLine = lines.first else {
                connection.cancel()
                return
            }

            let parts = requestLine.split(separator: " ")
            guard parts.count >= 2 else {
                connection.cancel()
                return
            }

            let method = String(parts[0])
            let path = String(parts[1])

            if method == "GET" && path == "/health" {
                self.sendHealthResponse(connection: connection)
                return
            }

            if method == "POST" && path == "/permission" {
                // Extract JSON body (after empty line)
                if let bodyRange = raw.range(of: "\r\n\r\n") {
                    let bodyString = String(raw[bodyRange.upperBound...])
                    if let bodyData = bodyString.data(using: .utf8),
                       let request = try? JSONDecoder().decode(PermissionRequest.self, from: bodyData) {

                        // Store connection to respond later
                        self.pendingContinuations[request.id] = connection
                        self.connections[request.id] = connection

                        DispatchQueue.main.async {
                            self.pendingRequests.append(request)
                        }
                        return
                    }
                }
            }

            // Bad request
            self.sendErrorResponse(connection: connection, status: 400, message: "Bad Request")
        }
    }

    private func sendHTTPResponse(connection: NWConnection, response: PermissionResponse) {
        guard let jsonData = try? JSONEncoder().encode(response),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            connection.cancel()
            return
        }

        let http = """
        HTTP/1.1 200 OK\r
        Content-Type: application/json\r
        Content-Length: \(jsonData.count)\r
        Connection: close\r
        \r
        \(jsonString)
        """

        connection.send(content: http.data(using: .utf8), contentContext: .finalMessage, isComplete: true, completion: .contentProcessed { _ in
            connection.cancel()
        })
    }

    private func sendHealthResponse(connection: NWConnection) {
        let body = "{\"status\":\"ok\"}"
        let http = """
        HTTP/1.1 200 OK\r
        Content-Type: application/json\r
        Content-Length: \(body.count)\r
        Connection: close\r
        \r
        \(body)
        """

        connection.send(content: http.data(using: .utf8), contentContext: .finalMessage, isComplete: true, completion: .contentProcessed { _ in
            connection.cancel()
        })
    }

    private func sendErrorResponse(connection: NWConnection, status: Int, message: String) {
        let body = "{\"error\":\"\(message)\"}"
        let http = """
        HTTP/1.1 \(status) \(message)\r
        Content-Type: application/json\r
        Content-Length: \(body.count)\r
        Connection: close\r
        \r
        \(body)
        """

        connection.send(content: http.data(using: .utf8), contentContext: .finalMessage, isComplete: true, completion: .contentProcessed { _ in
            connection.cancel()
        })
    }
}

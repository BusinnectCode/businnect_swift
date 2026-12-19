import XCTest
@testable import Businnect
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

let id = "11111111-2222-3333-4444-555555555555"

/// Answers every request with a fixed status and body and records the last one. Nothing leaves the process.
final class Mock: URLProtocol {
    static var status = 200
    static var answer = ""
    static var line = ""
    static var token: String?
    static var body = ""

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        var data = request.httpBody ?? Data()
        if let s = request.httpBodyStream {
            s.open()
            var buf = [UInt8](repeating: 0, count: 4096)
            while s.hasBytesAvailable { let n = s.read(&buf, maxLength: 4096); if n <= 0 { break }; data.append(buf, count: n) }
            s.close()
        }
        let url = request.url!
        Mock.line = "\(request.httpMethod!) " + url.absoluteString.replacingOccurrences(of: "https://x.test", with: "")
        Mock.token = request.value(forHTTPHeaderField: "USER-API-TOKEN")
        Mock.body = String(decoding: data, as: UTF8.self)
        client?.urlProtocol(self, didReceive: HTTPURLResponse(url: url, statusCode: Mock.status, httpVersion: nil, headerFields: nil)!, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(Mock.answer.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}

func mock(_ status: Int, _ answer: String) -> BusinnectClient {
    Mock.status = status
    Mock.answer = answer
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [Mock.self]
    return createClient(apiToken: "test-token", baseURL: "https://x.test/", session: URLSession(configuration: config))
}

func page(_ row: String) -> String { "{\"list\":[\(row)],\"total_list\":1,\"total_pages\":1}" }

func assertField(_ name: String, _ value: String, line: UInt = #line) {
    XCTAssertTrue(Mock.body.contains("name=\"\(name)\"\r\n\r\n\(value)\r\n"), "\(name) missing in \(Mock.body)", line: line)
}

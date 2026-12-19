import XCTest
@testable import Businnect

final class WebhookTests: XCTestCase {
    let path = "/api/v1/client/outbound-webhooks"
    let hook = "{\"id\":\"\(id)\",\"name\":\"n\",\"url\":\"https://x.test\",\"event_types\":[\"COMMENT_CREATED\"],\"is_active\":true,\"secret\":\"s\"}"

    func testListCreateGetUpdateAndDelete() async throws {
        let hooks = try await mock(200, "[\(hook)]").webhook.list()
        XCTAssertEqual(hooks[0].eventTypes, ["COMMENT_CREATED"])
        XCTAssertEqual(Mock.line, "GET \(path)")
        let made = try await mock(201, hook).webhook.create(name: "n", url: "u", eventTypes: ["COMMENT_CREATED"])
        XCTAssertEqual([made.secret, Mock.line], ["s", "POST \(path)"])
        XCTAssertEqual(Mock.body, "{\"event_types\":[\"COMMENT_CREATED\"],\"name\":\"n\",\"url\":\"u\"}")
        let one = try await mock(200, hook).webhook.get(id)
        XCTAssertTrue(one.isActive)
        XCTAssertEqual(Mock.line, "GET \(path)/\(id)")
        _ = try await mock(200, hook).webhook.update(id, isActive: false)
        XCTAssertEqual([Mock.line, Mock.body], ["PATCH \(path)/\(id)", "{\"is_active\":false}"])
        try await mock(204, "").webhook.delete(id)
        XCTAssertEqual(Mock.line, "DELETE \(path)/\(id)")
    }

    func testDeliveriesAndRotateSecret() async throws {
        let d = try await mock(200, "{\"list\":[{\"id\":\"d\",\"payload\":{\"event_id\":\"e\",\"data\":{\"post_id\":7}},\"attempt_count\":1}]}").webhook.deliveries(id, limit: 10)
        XCTAssertEqual(Mock.line, "GET \(path)/\(id)/deliveries?limit=10")
        XCTAssertEqual(d[0].payload["event_id"], .string("e"))
        XCTAssertEqual(d[0].payload["data"]?["post_id"], .number(7))
        let made = try await mock(200, hook).webhook.rotateSecret(id)
        XCTAssertEqual([made.secret, Mock.line], ["s", "POST \(path)/\(id)/rotate-secret"])
    }
}

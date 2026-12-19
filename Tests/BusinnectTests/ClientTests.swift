import XCTest
@testable import Businnect

final class ClientTests: XCTestCase {
    func testErrorCarriesStatusMessageAndBody() async {
        do {
            _ = try await mock(402, "{\"detail\":\"An active paid membership is required\"}").account.me()
            XCTFail("should throw")
        } catch let e as BusinnectApiError {
            XCTAssertEqual(e.status, 402)
            XCTAssertEqual(e.message, "An active paid membership is required")
            XCTAssertTrue(String(decoding: e.body, as: UTF8.self).contains("detail"))
        } catch { XCTFail("\(error)") }
    }

    func testAccount() async throws {
        let me = try await mock(200, "{\"username\":\"someone\"}").account.me()
        XCTAssertEqual([me.username, Mock.line, Mock.token], ["someone", "GET /api/v1/client/me", "test-token"])
        let list = try await mock(200, page("{\"name\":\"founders\",\"total_members\":3}")).account.communities(limit: 5)
        XCTAssertEqual(list.list[0].totalMembers, 3)
        XCTAssertEqual(Mock.line, "GET /api/v1/client/community/list?limit=5")
        try await mock(204, "").account.revokeToken()
        XCTAssertEqual(Mock.line, "DELETE /api/v1/client/api-token")
    }

    func testLiveSmokeReadOnly() async throws {
        guard let token = ProcessInfo.processInfo.environment["BUSINNECT_TEST_TOKEN"] else { throw XCTSkip("BUSINNECT_TEST_TOKEN not set") }
        let me = try await createClient(apiToken: token).account.me()
        XCTAssertFalse(me.username.isEmpty)
    }
}

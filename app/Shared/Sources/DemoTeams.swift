import Foundation

/// Coach mode and the parent page under `-demoData` (screenshots and the website videos):
/// a coached team, its board and a parent link, made up here, never fetched. Without
/// this the demo phone has no account and these screens only say "sign in".
enum DemoTeams {
    @MainActor static var isOn: Bool { DemoData.isEnabled }

    static let teams: APIClient.Teams? = decode("""
    {"coaching":[{"id":"demo-team","name":"Varsity Soccer","code":"K7MP3Q","trainerCode":null,"memberCount":18},
                 {"id":"demo-jv","name":"JV Soccer","code":"R2TX8W","trainerCode":null,"memberCount":14}],
     "member":[],"trainer":[]}
    """)

    static let joined: APIClient.Teams? = decode("""
    {"coaching":[],"member":[{"id":"demo-team","name":"Varsity Soccer","nickname":"Maya","shareHealth":true}],"trainer":[]}
    """)

    static let board: APIClient.TeamReadiness? = {
        func trend(_ s: String) -> String {
            "[" + s.map { c -> String in
                switch c { case "g": return "\"GREEN\""; case "a": return "\"AMBER\""; case "r": return "\"RED\""; default: return "null" }
            }.joined(separator: ",") + "]"
        }
        let rows: [(String, Bool, String?, Int, Int, Int, String)] = [
            ("Maya", true, "GREEN", 4, 3, 140, "ggaggg-gggagg"),
            ("Jordan", true, "AMBER", 3, 2, 80, "gga-ggaggaaga"),
            ("Sam", true, "GREEN", 5, 3, 165, "ggggggaggggggg"),
            ("Riley", false, nil, 2, 1, 35, "g-g--ag-g-g---"),
            ("Alex", true, "GREEN", 4, 3, 120, "gagggg-ggggagg"),
            ("Quinn", true, "RED", 3, 1, 30, "gggaggg-ggaarr"),
            ("Avery", true, "GREEN", 5, 4, 180, "gggggggggggggg"),
        ]
        let members = rows.map { r in
            """
            {"memberId":"\(r.0.lowercased())","nickname":"\(r.0)","checkedInToday":\(r.1),"readiness":\(r.2.map { "\"\($0)\"" } ?? "null"),
             "checkInsThisWeek":\(r.3),"sessionsThisWeek":\(r.4),"minutesThisWeek":\(r.5),"trend":\(trend(r.6)),"missedThisWeek":0,"sharesHealth":false,"health":null}
            """
        }
        return decode("{\"members\":[\(members.joined(separator: ","))]}")
    }()

    static let parentLink = URL(string: "https://api.lejacob.dev/athleteos/parent/demo-k7mp3q")
    static let parentEmail: APIClient.ParentEmail? = decode(#"{"email":"parent@example.com","confirmed":true}"#)

    private static func decode<T: Decodable>(_ json: String) -> T? {
        try? JSONDecoder().decode(T.self, from: Data(json.utf8))
    }
}

import Foundation
import XCTest
@testable import TegakiCalendar

// The version after 1.8 (docs/R1_9_CONTRACT.md 0s-21): which answer of the map service a card believes. The answers below are the
// service's own (2026-12-31, iOS 27 and macOS 27, on a Japanese device where nothing else is said; the lists of three names have
// addresses in English), cut to the lines the rule looks at. Nothing here goes over the network.
//
//   # typed text -> map | none          (⏎ is a line break)
//   ? what the card asked               = name | address | category | latitude | longitude   (one line for each find; | wide behind it: `isWide`)
//   ! what the card asked the list for  - name | where                                       (one line for each name)
//   + the same, of the list of addresses, quarters and towns
//
// `map`: the first find's place, unless a line says @ latitude | longitude.

@MainActor
final class CardPlaceRuleTests: XCTestCase {
    private struct Recorded {
        var typed: String
        var map = false
        var at: CardCoordinate?
        var finds: [String: [CardPlaceFind]] = [:]
        /// By the sign and the text: "! 名古屋駅", "+ 銀座".
        var lists: [String: [CardPlaceName]] = [:]
    }

    private static let recorded: [Recorded] = {
        var all: [Recorded] = [], asked = ""
        for line in answers.split(separator: "\n").map(String.init) {
            let rest = String(line.dropFirst(2)).replacingOccurrences(of: "⏎", with: "\n"), cells = rest.components(separatedBy: " | ")
            switch line.first {
            case "#":
                let parts = rest.components(separatedBy: " -> ")
                all.append(Recorded(typed: parts[0], map: parts[1].hasPrefix("map")))
            case "?":
                asked = rest
                all[all.count - 1].finds[asked] = []
            case "=":
                let at = CardCoordinate(latitude: Double(cells[3])!, longitude: Double(cells[4])!)!
                all[all.count - 1].finds[asked]!.append(CardPlaceFind(name: cells[0], address: cells[1],
                                                                      category: cells[2] == "-" ? nil : "MKPOICategory" + cells[2], coordinate: at,
                                                                      isWide: cells.last == "wide"))
                if all[all.count - 1].map, all[all.count - 1].at == nil { all[all.count - 1].at = at }
            case "@":
                all[all.count - 1].at = CardCoordinate(latitude: Double(cells[0])!, longitude: Double(cells[1])!)
            case "!", "+":
                asked = "\(line.first!) " + rest
                all[all.count - 1].lists[asked] = []
            case "-":
                all[all.count - 1].lists[asked]!.append(CardPlaceName(title: cells[0], place: cells.count > 1 ? cells[1] : ""))
            default: break
            }
        }
        return all
    }()

    private struct NotRecorded: Error { var asked: String }

    private func service(_ recorded: Recorded, _ asked: @escaping (String) -> Void) -> CardPlaceService {
        CardPlaceService(search: { text in
            asked(text)
            guard let finds = recorded.finds[text] else { throw NotRecorded(asked: text) }
            return finds
        }, names: { text in
            asked(text)
            guard let names = recorded.lists["! " + text] else { throw NotRecorded(asked: "! " + text) }
            return names
        }, addresses: { text in
            asked(text)
            guard let names = recorded.lists["+ " + text] else { throw NotRecorded(asked: "+ " + text) }
            return names
        })
    }

    // MARK: The recorded answers

    func testARecordedAnswerGivesTheRightMapOrNone() async {
        XCTAssertGreaterThan(Self.recorded.filter(\.map).count, 25)
        XCTAssertGreaterThan(Self.recorded.filter { !$0.map }.count, 35)
        for recorded in Self.recorded {
            guard let question = CardPlaceRule.question(recorded.typed) else {
                XCTFail("\(recorded.typed) is asked")
                continue
            }
            var asked: [String] = []
            do {
                let place = try await CardPlaceRule.place(question, service(recorded) { asked.append($0) })
                XCTAssertEqual(place, recorded.at, recorded.typed)
            } catch {
                XCTFail("\(recorded.typed): \(error)")
            }
            // At most two questions, and nothing in them that was not typed.
            XCTAssertLessThanOrEqual(asked.count, 2, recorded.typed)
            for words in asked { XCTAssertTrue(CardPlaceRule.fold(recorded.typed).contains(CardPlaceRule.fold(words)), "\(recorded.typed): \(words)") }
        }
    }

    /// An address with its prefecture, city or postcode needs one question; a name, a landmark, a quarter and an address that another town may
    /// have too a second one.
    func testHowOftenTheServiceIsAsked() async throws {
        for (typed, times) in [("東京都新宿区西新宿2-8-1", 1), ("札幌市北区北6条西4丁目", 1), ("東京タワー", 2), ("Unter den Linden 77, 10117 Berlin", 1),
                               ("会議室 3", 1), ("会議室 3\n東京都千代田区丸の内1-9-1", 1), ("大阪市北区", 1), ("京都", 2), ("名古屋駅", 2), ("福島駅", 2),
                               ("西区みなとみらい2-2-1", 2), ("10 Downing Street, London", 2)] {
            let recorded = try XCTUnwrap(Self.recorded.first { $0.typed == typed }, typed)
            var asked = 0
            _ = try await CardPlaceRule.place(typed, service(recorded) { _ in asked += 1 })
            XCTAssertEqual(asked, times, typed)
        }
    }

    // MARK: What is not asked at all

    func testTextsThatAreNoPlaceAreNotSent() {
        for text in ["", "   ", "。", "?", "🏠", "A", "3", String(repeating: "資料は前日までに共有してください。", count: 20)] { XCTAssertNil(CardPlaceRule.question(text), text) }
        XCTAssertEqual(CardPlaceRule.question("東京駅"), "東京駅")
        XCTAssertEqual(CardPlaceRule.question("집들이"), "집들이")
    }

    /// Nothing with a link, a mail address, a telephone number, a meeting's number or a passcode goes to the map service, however it is written
    /// and in whichever of the ten languages. (Most of these no list of words would know: the rule is that a number must stand in an address.)
    func testLinksNumbersAndMailAddressesAreNotSent() {
        for text in ["https://example.com/j/123456789", "www.example.com/room", "example.com/secret/doc?token=abcd", "meet.example.com/abc-defg-hij", "example.us/j/85912345678?pwd=abcDEF",
                     "example.com", "http://a.b/ c", "https：//example.com/abc", "ＷＷＷ．example.com/x", "msteams://example.com/l/meetup", "msteams:/l/meetup-join/19:abc", "facetime:taro",
                     "a@example.com", "a＠example.com", "mailto:a@example.com",
                     "03-1234-5678", "０３−１２３４−５６７８", "03 1234 5678", "(03) 1234-5678", "0312345678", "+1 555-0100", "+81-3-1234-5678", "tel:03-1234-5678", "TEL 1234-5678", "☎ 0120-12-3456",
                     "田中 090-1234-5678", "Dr. Smith +1 (415) 555-0100", "Praxis Weber 089 123456", "ID 812 3456 7890 パスコード 123456", "会議 ID 312 456 789", "Room 4 passcode: x7Kq",
                     "渋谷区役所03-1234-5678", "港区の佐藤 03-1234-5678",
                     // Links without http, of every ending.
                     "www.example.ch", "example.it", "studio.example", "example.co.nz 受付", "example.berlin/abc", "intranet.example Raum 5", "192.0.2.1 会議室",
                     // Telephones behind a word, with a stroke, in two groups.
                     "内線1234", "内線 123 田中", "渋谷区役所内線1234", "港区会議室番号1234", "朝阳区会议室会议号1234", "1234 Weber", "電話 田中 1234", "港区 田中 1234", "港区 田中 12-3456", "Tel.: 030/1234567", "030 / 123 456 7 Praxis Weber",
                     "+49 30 / 123456 Praxis", "Joe's Pizza 555-0100", "1-800-FLOWERS", "Durchwahl 4455 Weber", "poste 1234 Dupont", "interno 1234 Rossi", "ramal 1234 Silva", "ext. 123 García",
                     "Ext 12 Smith", "내선 1234 김철수",
                     // Meetings and passcodes.
                     "会议号 123 456 789", "會議號 123456789 台北", "회의 번호 123 456 789", "Besprechungsnummer 123 456 789", "n° de réunion 812 3456 7890", "Raum 5, 812,345,678", "código da reunião 123 456 789",
                     "codice riunione 123 456 789", "meet abc-defg-hij", "密码 123456 会议室", "密碼：abcd 會議室", "口令 abcd 会议室", "暗証 4821", "비밀번호 1234 회의실", "비밀번호: abcd 회의실",
                     "Kennwort 1234 Raum 5", "Kennwort: Sonne Raum 5", "Raum 5, Kennwort 1234", "Zugangscode: 445566 Raum", "contraseña 1234 sala 2", "contraseña: sol sala 2", "Code d'accès 445566",
                     "Code d’accès : 45", "mot de passe: soleil salle 3", "codice 445 sala", "senha: sol sala 2", "Room 4, code: 12", "x7Kq9 Room 4",
                     // Numbers of other things.
                     "Kundennummer 1234567 Bank", "予約番号 AB12CD34", "社員番号 1234", "IBAN DE00 1234 5678 9012", "Buchung X7K9Q2"] {
            XCTAssertNil(CardPlaceRule.question(text), text)
        }
        // What is a place is asked without the rest.
        for (typed, asked) in [(" 渋谷ヒカリエ https://example.com/map \n", "渋谷ヒカリエ"), ("渋谷ヒカリエ example.com/j/812?pwd=ab", "渋谷ヒカリエ"), ("渋谷ヒカリエ a@example.com", "渋谷ヒカリエ"),
                               ("〒150-0001 渋谷区神宮前1-2-3 担当 佐藤 090-1234-5678 暗証 4821", "渋谷区神宮前1-2-3"), ("東京タワー\n東京都港区芝公園4-2-8\nTEL 03-1234-5678", "東京都港区芝公園4-2-8"),
                               ("東京都港区芝公園4-2-8 105-0011", "東京都港区芝公園4-2-8"), ("内線1234 東京都港区芝公園4-2-8 田中", "東京都港区芝公園4-2-8"),
                               ("会議室A example.nz/j/812", "会議室A")] {
            XCTAssertEqual(CardPlaceRule.question(typed), asked, typed)
        }
        // Numbers of an address are no telephone.
        for text in ["〒160-0023 東京都新宿区西新宿2-8-1", "350 5th Ave, New York, NY 10118-0110", "札幌市北区北8条西5丁目", "Bahnhofstr. 12, 8001 Zürich", "10 Downing Street, London SW1A 2AA", "St. Pauli",
                     "Washington, D.C.", "No. 7 Main St", "会議室 1-2", "100-0005 東京都千代田区丸の内1-9-1", "旭区今宿東町1555", "東京都 港区 六本木 6-10-1", "京都市中京区寺町通御池上る上本能寺前町488",
                     "上海市黄浦区人民大道2000号", "04524 서울특별시 중구 세종대로 110", "부산광역시 해운대구 우동 1500", "1600 Pennsylvania Avenue NW, Washington, DC 20500", "1060 W Addison St Chicago IL 60613",
                     "2 Macquarie Street, Sydney NSW 2000", "Rathausplatz 1\n50667 Köln", "12 bis Rue de Rivoli, 75004 Paris", "Rua Augusta 100, 1100-053 Lisboa", "24 Sussex Drive, Ottawa ON K1M 1M4",
                     // And so are floors and the numbers of names.
                     "SHIBUYA109", "渋谷ヒカリエ 8F", "会議室 1-2 10F", "成田空港第2ターミナル", "O2 Arena, London", "Studio 54", "Pin Oak Park", "U.S. Embassy, Berlin"] {
            XCTAssertEqual(CardPlaceRule.question(text), text)
        }
    }

    /// A number that stands where an address could have one, and is none: behind somebody's name in the east, at the start of a piece in the
    /// west, in groups. (The texts are made up.)
    func testNumbersThatOnlyLookLikeAnAddressAreNotSent() {
        for text in [// Telephones behind a name with a letter of a town in it (木村, 市役所, 朝阳区, 길).
                     "木村歯科22-3456", "中村医院72-2101", "北村445-6677", "朝阳区王医生138-0000-0000", "홍길동 1234-5678", "역삼동 김대리 234-5678", "강남구 역삼동 1234-5678",
                     // Passcodes behind a name, a room, a member's card, also behind a whole address.
                     "中村4455", "渋谷区佐藤4821", "渋谷区中村4455", "京都市中京区佐藤4821", "有楽町会議室3311", "港区芝浦3-1-1木村4455", "海淀区门禁4821", "超市会员4821", "도어코드가 4821",
                     // The number comes first in its piece, as a postcode does.
                     "Sparkasse, 44556 Konto", "4821 Klingel, Praxis Weber", "Ferienwohnung\n0831 Schlüsselbox", "Lobby, 4821 then star", "Airbnb (4821 front door)", "Sala 2, 77889 pratica",
                     // A state has two letters and five digits behind it (or is in Australia).
                     "2 adults, REF 48213", "3 Zimmer, NR 4455",
                     // Codes in groups, and more words for a passcode.
                     "解錠コード K7QF-9XTM", "Gutschein AB12-CD34-EF56", "Kundennr. A4-B7-C9", "WLAN: PW Sonne", "mdp soleil salle 3", "비번 하늘", "合言葉 山と川", "暗号 山と川 会議室"] {
            XCTAssertNil(CardPlaceRule.question(text), text)
        }
        // Addresses of the same forms are asked.
        for text in ["神奈川県足柄下郡箱根町元箱根1390", "東京都八王子市高尾町2177", "渋谷区渋谷2-21-1 11階", "上海市静安区南京西路1601号", "서울특별시 강남구 테헤란로 152", "부산 해운대구 우동 1500",
                     "Hauptstr. 12b, 69117 Heidelberg", "Marienplatz 8\n80331 München", "4 rue de la République, 69001 Lyon", "180 Lonsdale St, Melbourne VIC 3000", "Hall B12, Berlin"] {
            XCTAssertEqual(CardPlaceRule.question(text), text)
        }
    }

    /// A question that failed says so, the first one and the second one: the card asks again when it opens again.
    func testAFailureIsNoAnswer() async {
        struct Gone: Error {}
        let station = CardPlaceFind(name: "名古屋駅", address: "愛知県名古屋市中村区, 名駅", category: "MKPOICategoryPublicTransport",
                                    coordinate: CardCoordinate(latitude: 35.1709, longitude: 136.8815)!)
        let first = await CardGeocoder.look("名古屋駅", CardPlaceService(search: { _ in throw Gone() }, names: { _ in [] }, addresses: { _ in [] }))
        XCTAssertEqual(first, .unreachable)
        let second = await CardGeocoder.look("名古屋駅", CardPlaceService(search: { _ in [station] }, names: { _ in throw Gone() }, addresses: { _ in [] }))
        XCTAssertEqual(second, .unreachable)
        let hall = address("丸の内1丁目9-1", "〒100-0005, 東京都千代田区, 丸の内1丁目9-1")
        let third = await CardGeocoder.look("千代田区丸の内1-9-1", CardPlaceService(search: { _ in [hall] }, names: { _ in [] }, addresses: { _ in throw Gone() }))
        XCTAssertEqual(third, .unreachable)
        let both = await CardGeocoder.look("名古屋駅", CardPlaceService(search: { _ in [station] }, names: { _ in [.init(title: "名古屋駅", place: "愛知県名古屋市中村区, 則武")] }, addresses: { _ in [] }))
        XCTAssertEqual(both, .found(station.coordinate))
        let nothing = await CardGeocoder.look("名古屋駅", CardPlaceService(search: { _ in [] }, names: { _ in [] }, addresses: { _ in [] }))
        XCTAssertEqual(nothing, .nowhere)
    }

    // MARK: The address

    private func address(_ name: String, _ whole: String) -> CardPlaceFind {
        CardPlaceFind(name: name, address: whole, category: nil, coordinate: CardCoordinate(latitude: 35, longitude: 139)!)
    }

    /// One number, however it is written; and never a part of a longer one.
    func testTheNumberOfAnAddress() {
        let tower = address("芝公園4丁目2-8", "〒105-0011, 東京都港区, 芝公園4丁目2-8")
        for typed in ["東京都港区芝公園4-2-8", "東京都港区芝公園４丁目２番８号", "港区芝公園四丁目2番8号", "東京都 港区 芝公園 4−2−8", "港区芝公園4ー2ー8 1階", "〒105-0011 芝公園4-2-8"] {
            XCTAssertTrue(CardPlaceRule.isAddress(tower, typed: typed), typed)
        }
        for typed in ["東京都港区芝公園4-2-80", "東京都港区芝公園4-2-8-3", "東京都港区芝公園4-2", "東京都港区芝公園14-2-8", "東京都港区芝4-2-8", "芝公園4-2-8", "会議室 芝公園4-2-8"] {
            XCTAssertFalse(CardPlaceRule.isAddress(tower, typed: typed), typed)
        }
        let street = address("350 5th Ave", "350 5th Ave, New York, NY  10118, United States")
        for typed in ["350 5th Ave, New York", "350 5TH AVE, NY 10118", "350 Fifth Avenue, New York, NY 10118"] {
            XCTAssertTrue(CardPlaceRule.isAddress(street, typed: typed), typed)
        }
        for typed in ["350 5th Ave", "35 5th Ave, New York", "350 Main St, New York", "350 5th Ave, United States"] {
            XCTAssertFalse(CardPlaceRule.isAddress(street, typed: typed), typed)
        }
    }

    /// A phone in another language than the text: the numbers are compared, all of them, and the town must have been typed.
    func testAnAddressInAnotherAlphabet() {
        let hall = address("8-1, Nishishinjuku 2-Chōme", "8-1, Nishishinjuku 2-Chōme, Shinjuku, Tokyo, Japan 160-0023")
        XCTAssertTrue(CardPlaceRule.isAddress(hall, typed: "東京都新宿区西新宿2-8-1"))
        XCTAssertTrue(CardPlaceRule.isAddress(hall, typed: "都庁 東京都新宿区西新宿2丁目8番1号"))
        XCTAssertFalse(CardPlaceRule.isAddress(hall, typed: "東京都新宿区西新宿2-8-11"))
        XCTAssertFalse(CardPlaceRule.isAddress(hall, typed: "西新宿2-8-1"), "no town")
        XCTAssertFalse(CardPlaceRule.isAddress(hall, typed: "東京都新宿区歌舞伎町2-8-1"), "another street")
        XCTAssertFalse(CardPlaceRule.isAddress(hall, typed: "東京都渋谷区西新宿2-8-1"), "another town")
        XCTAssertFalse(CardPlaceRule.isAddress(hall, typed: "新宿区西新宿2-8-1"), "a list in Latin letters could not tell another town")
        XCTAssertFalse(CardPlaceRule.isAddress(address("Shinjuku 3", "Shinjuku 3, Tokyo, Japan"), typed: "東京都新宿区新宿3"), "one number says little")
    }

    func testTheAddressInsideALongerText() {
        XCTAssertEqual(CardPlaceRule.addressPart("会議室 3\n東京都千代田区丸の内1-9-1"), "東京都千代田区丸の内1-9-1")
        XCTAssertEqual(CardPlaceRule.addressPart("Hall\nMain Street 5\n10117 Berlin"), "Main Street 5\n10117 Berlin")
        XCTAssertEqual(CardPlaceRule.addressPart("東京都庁 (東京都新宿区西新宿2-8-1)"), "東京都新宿区西新宿2-8-1")
        for text in ["東京都新宿区西新宿2-8-1", "会議室 3", "渋谷ヒカリエ 8F", "受付\n着いたら電話", "10 Downing Street, London", "Hauptstr. 5\n80331 München"] {
            XCTAssertNil(CardPlaceRule.addressPart(text), text)
        }
    }

    /// The address inside a longer text is asked first and alone. When it finds nothing the whole text is asked, and only a place that needs
    /// no third question is shown.
    func testTheWholeTextIsTheSecondQuestion() async throws {
        let hall = CardPlaceFind(name: "市民会館", address: "〒700-0823, 岡山県岡山市北区, 4丁目1-1", category: "MKPOICategoryLandmark", coordinate: CardCoordinate(latitude: 34.66, longitude: 133.93)!)
        for (typed, part, place) in [("市民会館 岡山県岡山市北区4", "岡山県岡山市北区4", hall.coordinate), ("市民会館 北区4", "北区4", nil)] {
            var asked: [String] = []
            let found = try await CardPlaceRule.place(typed, CardPlaceService(search: { text in
                asked.append(text)
                return text == typed ? [hall] : []
            }, names: { text in
                asked.append(text)
                return []
            }, addresses: { text in
                asked.append(text)
                return []
            }))
            XCTAssertEqual(found, place, typed)
            XCTAssertEqual(asked, [part, typed])
        }
    }

    /// The service's list knows 4-2-8 only with the plain stroke.
    func testTheListIsAskedForPlainNumbers() async throws {
        let tower = address("芝公園4丁目2-8", "〒105-0011, 東京都港区, 芝公園4丁目2-8")
        for typed in ["港区芝公園4ー2ー8", "港区芝公園4−2−8", "港区芝公園4-2-8"] {
            let place = try await CardPlaceRule.place(typed, CardPlaceService(search: { _ in [tower] }, names: { _ in [] }, addresses: { text in
                XCTAssertEqual(text, "港区芝公園4-2-8")
                return [CardPlaceName(title: "芝公園4-2-8", place: "東京都港区")]
            }))
            XCTAssertEqual(place, tower.coordinate, typed)
        }
    }

    /// The street and the town stand in the answer whole, as words: no part of a longer one.
    func testAnAddressIsBelievedWhole() {
        for (typed, name, whole) in [
            ("10 King Street, London", "10 King St", "10 King St, East London, 5201, South Africa"), ("25 High Street, Newport", "25 High Water", "25 High Water, Newport Coast, CA  92657, United States"),
            ("5 Park Road, London", "5 Kelland Close, Park Road", "5 Kelland Close, Park Road, London, N8 8JS, England"), ("123 Main Street, Portland", "123 SE Main St", "123 SE Main St, Portland, OR  97214, United States"),
            ("123 Main Street, Springfield, IL", "123 Main St", "123 Main St, Springfield, MA  01108, United States"), ("Hauptstraße 5, 4020 Linz", "Hauptstraße 5", "Hauptstraße 5, 4020 Basel, Schweiz"),
            ("Neue Hauptstraße 5, Berlin", "Hauptstraße 5", "Hauptstraße 5, 10827 Berlin, Deutschland"), ("港区本町1-1-1", "本町1丁目1-1", "〒100-0001, 東京都北港区, 本町1丁目1-1"), ("北区本町1-1-1", "島田本町1丁目1-1", "〒700-0033, 岡山県岡山市北区, 島田本町1丁目1-1"),
            ("大阪市中央区日本橋1-4-1", "日本橋1丁目4-1", "〒103-0027, 東京都中央区, 日本橋1丁目4-1"), ("大阪市 中央区 日本橋1-4-1", "日本橋1丁目4-1", "〒103-0027, 東京都中央区, 日本橋1丁目4-1")
        ] {
            XCTAssertFalse(CardPlaceRule.isAddress(address(name, whole), typed: typed), typed)
            XCTAssertEqual(CardPlaceRule.verdict(typed, [address(name, whole)]), .nothing, typed)
        }
        // Only an address that has no kind is one: this is a bar.
        var bar = address("10 Downing Street", "10 Downing Street, London, SW1A 2AA, England")
        XCTAssertTrue(CardPlaceRule.isAddress(bar, typed: "10 Downing Street, London"))
        bar.category = "MKPOICategoryNightlife"
        XCTAssertFalse(CardPlaceRule.isAddress(bar, typed: "10 Downing Street, London"))
    }

    /// The town of a typed address is the only one of its name with the prefecture, the state or the postcode, or when it is a Japanese city
    /// (府中市 and 伊達市 are two each); every other one is looked up in the list.
    func testWhichTownIsTheOnlyOne() async throws {
        let hall = address("中央3丁目2-1", "〒430-0929, 静岡県浜松市中央区, 中央3丁目2-1"), fuchu = address("宮西町2丁目24", "〒183-0022, 東京都府中市, 宮西町2丁目24")
        for typed in ["静岡県浜松市中央区中央3-2-1", "浜松市中央区中央3-2-1", "〒430-0929 中央区中央3-2-1"] { XCTAssertEqual(CardPlaceRule.verdict(typed, [hall]), .place(hall.coordinate), typed) }
        XCTAssertEqual(CardPlaceRule.verdict("中央区中央3-2-1", [hall]), .address(hall))
        XCTAssertEqual(CardPlaceRule.verdict("東京都府中市宮西町2-24", [fuchu]), .place(fuchu.coordinate))
        XCTAssertEqual(CardPlaceRule.verdict("府中市宮西町2-24", [fuchu]), .address(fuchu))
        // The postcode before an address is not asked, and still tells the town.
        for (typed, place) in [("〒430-0929 中央区中央3-2-1", hall.coordinate), ("〒460-0002 中央区中央3-2-1", nil)] {
            let found = try await CardPlaceRule.place(typed, CardPlaceService(search: { $0 == "中央区中央3-2-1" ? [hall] : [] }, names: { _ in [] }, addresses: { _ in [] }))
            XCTAssertEqual(found, place, typed)
        }
        let main = address("100 Main St", "100 Main St, Springfield, MA  01108, United States"), downing = address("10 Downing Street", "10 Downing Street, London, SW1A 2AA, England")
        for typed in ["100 Main Street, Springfield, MA", "100 Main St, Springfield 01108"] { XCTAssertEqual(CardPlaceRule.verdict(typed, [main]), .place(main.coordinate), typed) }
        XCTAssertEqual(CardPlaceRule.verdict("100 Main St, Springfield", [main]), .address(main))
        XCTAssertEqual(CardPlaceRule.verdict("10 Downing Street, London SW1A 2AA", [downing]), .place(downing.coordinate))
        XCTAssertEqual(CardPlaceRule.verdict("10 Downing Street, London", [downing]), .address(downing))
    }

    /// One other town with the same address in the list, a list without the address and a full list: no map.
    func testAnAddressThatAnotherTownHasToo() {
        let hall = address("丸の内1丁目9-1", "〒100-0005, 東京都千代田区, 丸の内1丁目9-1"), typed = "千代田区丸の内1-9-1"
        func line(_ title: String, _ place: String) -> CardPlaceName { CardPlaceName(title: title, place: place) }
        let own = line("丸の内1-9-1", "東京都千代田区"), full = (10..<24).map { line("丸の内1-9-\($0)", "東京都千代田区") }
        XCTAssertTrue(CardPlaceRule.isOnlyAddress(hall, typed: typed, among: [own, line("丸の内1-9-1", "愛知県名古屋市中区"), line("丸の内1-9-10", "東京都千代田区")]), "中区 was not typed")
        XCTAssertFalse(CardPlaceRule.isOnlyAddress(hall, typed: typed, among: [own, line("丸の内1-9-1", "長野県松本市千代田区")]))
        XCTAssertFalse(CardPlaceRule.isOnlyAddress(hall, typed: typed, among: [own, line("丸の内1-9-1", "")]), "it does not say where")
        XCTAssertFalse(CardPlaceRule.isOnlyAddress(hall, typed: typed, among: [line("丸の内1-9-10", "東京都千代田区")]))
        XCTAssertFalse(CardPlaceRule.isOnlyAddress(hall, typed: typed, among: []))
        XCTAssertTrue(CardPlaceRule.isOnlyAddress(hall, typed: typed, among: [own] + full.dropLast()))
        XCTAssertFalse(CardPlaceRule.isOnlyAddress(hall, typed: typed, among: [own] + full), "a full list may have left one out")
    }

    // MARK: The name

    /// 中央, 公園, 会館 … are in every town and tell none, neither typed beside a name nor in the name itself.
    func testWordsThatAreInEveryTown() {
        func find(_ name: String, _ address: String) -> CardPlaceFind {
            CardPlaceFind(name: name, address: address, category: "MKPOICategoryStore", coordinate: CardCoordinate(latitude: 35.67, longitude: 139.77)!)
        }
        let inCentre = "〒104-0061, 東京都中央区, 銀座1丁目1-1"
        XCTAssertEqual(CardPlaceRule.verdict("さくら会館 銀座", [find("さくら会館", inCentre)]), .named(find("さくら会館", inCentre), words: "さくら会館 銀座"))
        XCTAssertEqual(CardPlaceRule.verdict("さくら会館 中央", [find("さくら会館", inCentre)]), .nothing)
        XCTAssertEqual(CardPlaceRule.verdict("銀座会館", [find("銀座会館", inCentre)]), .named(find("銀座会館", inCentre), words: "銀座会館"))
        XCTAssertEqual(CardPlaceRule.verdict("中央会館", [find("中央会館", inCentre)]), .nothing)
        // 「京都」 is not in 東京都.
        XCTAssertEqual(CardPlaceRule.verdict("さくら会館 京都", [find("さくら会館", inCentre)]), .nothing)
    }

    /// A town and 店, 校, オフィス: which one, only the reader knows, also when one on the map is called just that. With a name of its own it
    /// is one place.
    func testATownAndAWordForOnesOwnPlace() {
        func find(_ name: String) -> CardPlaceFind {
            CardPlaceFind(name: name, address: "〒220-0004, 神奈川県横浜市西区, 北幸1丁目", category: "MKPOICategorySchool", coordinate: CardCoordinate(latitude: 35.47, longitude: 139.62)!)
        }
        for name in ["横浜校", "横浜店", "横浜オフィス", "横浜 教室"] { XCTAssertEqual(CardPlaceRule.verdict(name, [find(name)]), .nothing, name) }
        for name in ["横浜学院高校", "横浜みなみ書店"] { XCTAssertEqual(CardPlaceRule.verdict(name, [find(name)]), .named(find(name), words: name), name) }
    }

    /// A town beside the name ends the question only when it is the only one of its name; 「北区」 is in a dozen cities.
    func testATownBesideTheName() {
        func find(_ name: String, _ address: String) -> CardPlaceFind {
            CardPlaceFind(name: name, address: address, category: "MKPOICategoryTheater", coordinate: CardCoordinate(latitude: 34.66, longitude: 133.93)!)
        }
        let hall = find("市民会館", "〒700-0823, 岡山県岡山市北区, 丸の内2丁目1-1"), palace = find("Palace Theatre", "4 Main St, Newport, RI  02840, United States"), fuchu = find("市民会館", "〒183-0022, 東京都府中市, 宮西町2丁目24")
        for (typed, find) in [("市民会館 岡山市", hall), ("市民会館 岡山県岡山市北区", hall), ("岡山市北区 市民会館", hall), ("Palace Theatre, Newport, RI", palace)] {
            XCTAssertEqual(CardPlaceRule.verdict(typed, [find]), .place(find.coordinate), typed)
        }
        for (typed, find) in [("市民会館 北区", hall), ("市民会館 府中市", fuchu), ("Palace Theatre, Newport", palace)] {
            XCTAssertEqual(CardPlaceRule.verdict(typed, [find]), .named(find, words: typed), typed)
        }
    }

    /// A full list may have left another town out: then the place must tell its own town.
    func testAFullListOfNames() {
        func hospital(_ name: String) -> CardPlaceFind {
            CardPlaceFind(name: name, address: "〒370-0836, 群馬県高崎市, 若松町96", category: "MKPOICategoryHospital", coordinate: CardCoordinate(latitude: 36.3, longitude: 139)!)
        }
        func list(_ name: String, _ n: Int) -> [CardPlaceName] {
            [CardPlaceName(title: name, place: "群馬県高崎市, 若松町96")] + (1..<n).map { CardPlaceName(title: "\(name) \($0)号館", place: "群馬県高崎市, 若松町") }
        }
        XCTAssertTrue(CardPlaceRule.isAlone(hospital("さくら病院"), among: list("さくら病院", 14)))
        XCTAssertFalse(CardPlaceRule.isAlone(hospital("さくら病院"), among: list("さくら病院", 15)))
        XCTAssertTrue(CardPlaceRule.isAlone(hospital("高崎病院"), among: list("高崎病院", 15)))
    }

    /// The service names one landmark where many towns have one. Another one of its name in the list ends it, except for a name that has its own
    /// city in it (東京タワー; another one stands in 津市), when no other one's address could be in that name.
    func testALandmarkThatAnotherTownHasToo() {
        func landmark(_ name: String, _ address: String) -> CardPlaceFind {
            CardPlaceFind(name: name, address: address, category: "MKPOICategoryLandmark", coordinate: CardCoordinate(latitude: 35, longitude: 139)!)
        }
        func alone(_ find: CardPlaceFind, _ others: String...) -> Bool {
            CardPlaceRule.isAlone(find, among: ([find.address] + others).map { CardPlaceName(title: find.name, place: $0) })
        }
        let tower = landmark("東京タワー", "〒105-0011, 東京都港区, 芝公園4丁目2-8"), mita = landmark("三田タワー", "〒669-1528, 兵庫県三田市, 駅前町1-1")
        XCTAssertTrue(alone(landmark("清水寺", "〒605-0862, 京都府京都市東山区, 清水1丁目294")))
        XCTAssertFalse(alone(landmark("清水寺", "〒605-0862, 京都府京都市東山区, 清水1丁目294"), "〒673-1402, 兵庫県加東市, 平木1194"), "清水 is the quarter, called after it")
        XCTAssertFalse(alone(landmark("鼓楼", "中国江苏省南京市鼓楼区中山北路1号"), "中国陕西省西安市莲湖区北院门1号"), "and so is 鼓楼区")
        XCTAssertFalse(alone(landmark("Plaza Mayor", "Plaza Mayor, 28012 Madrid, España"), "Cáceres, España"))
        for place in ["〒514-0002, 三重県津市, 島崎町9", "9, Shimazakicho, Tsu, Mie, Japan 514-0002"] { XCTAssertTrue(alone(tower, place), place) }
        XCTAssertTrue(alone(landmark("London Eye", "Riverside Building, London, SE1 7PB, England"), "Orlando, FL, United States"))
        XCTAssertTrue(alone(mita, "〒496-0000, 愛知県津島市, 南町1"))
        for place in ["〒108-0073, 東京都港区, 三田3丁目5-2", "5-2, Mita 3-Chōme, Minato, Tokyo, Japan 108-0073"] { XCTAssertFalse(alone(mita, place), "三田 is there too: \(place)") }
        // A list that is not full need not have it; a full one must, and then there is no exception.
        let full = (1...15).map { CardPlaceName(title: "東京タワー通り \($0)", place: "東京都港区") }, own = CardPlaceName(title: "東京タワー", place: tower.address), other = CardPlaceName(title: "東京タワー", place: "三重県津市")
        for (names, isAlone) in [([], true), (full.dropLast(), true), (full, false), ([own] + full.dropLast(), true), ([own, other] + full.dropLast(2), false), ([own, other] + full.dropLast(3), true)] {
            XCTAssertEqual(CardPlaceRule.isAlone(tower, among: Array(names)), isAlone, "\(names.count)")
        }
    }

    // MARK: A town or a quarter alone

    /// The middle of 銀座 is shown for 「銀座」; not for a longer or a shorter name, and not when the list has another one.
    func testAQuarterIsItsOwnNameWhole() {
        func area(_ name: String, _ whole: String) -> CardPlaceFind { address(name, whole) }
        func line(_ title: String, _ place: String) -> CardPlaceName { CardPlaceName(title: title, place: place) }
        let ginza = area("銀座", "東京都中央区, 銀座"), kyoto = area("京都市", "京都府京都市"), kita = area("北区", "大阪府大阪市北区")
        XCTAssertEqual(CardPlaceRule.verdict("銀座", [ginza]), .area(ginza))
        XCTAssertEqual(CardPlaceRule.verdict("中央区銀座", [ginza]), .area(ginza))
        XCTAssertEqual(CardPlaceRule.verdict("東京都中央区銀座", [ginza]), .place(ginza.coordinate))
        XCTAssertEqual(CardPlaceRule.verdict("京都", [kyoto]), .area(kyoto))
        XCTAssertEqual(CardPlaceRule.verdict("大阪市北区", [kita]), .place(kita.coordinate))
        XCTAssertEqual(CardPlaceRule.verdict("北区", [kita]), .area(kita))
        for (typed, find) in [("銀座", area("銀座町", "静岡県熱海市, 銀座町")), ("東京都北区", kita), ("都", kyoto), ("本社", area("島本町", "大阪府三島郡島本町")), ("町田市", area("北町田市", "東京都北町田市"))] {
            XCTAssertEqual(CardPlaceRule.verdict(typed, [find]), .nothing, typed)
        }
        XCTAssertTrue(CardPlaceRule.isOnlyArea(ginza, typed: "銀座", among: [line("銀座", "東京都中央区"), line("銀座町", "静岡県熱海市"), line("銀座7ビル銀座7丁目14-14", "東京都中央区")]))
        XCTAssertFalse(CardPlaceRule.isOnlyArea(ginza, typed: "銀座", among: [line("銀座", "東京都中央区"), line("銀座", "徳島県徳島市")]))
        XCTAssertFalse(CardPlaceRule.isOnlyArea(ginza, typed: "銀座", among: []))
        XCTAssertTrue(CardPlaceRule.isOnlyArea(kyoto, typed: "京都", among: [line("京都府", ""), line("京都市", "京都府"), line("京都御苑", "京都府京都市上京区")]), "the prefecture around it is no other one")
        XCTAssertFalse(CardPlaceRule.isOnlyArea(kyoto, typed: "京都", among: [line("京都府", ""), line("京都御苑", "京都府京都市上京区")]), "it is not in the list itself")
        XCTAssertFalse(CardPlaceRule.isOnlyArea(ginza, typed: "銀座", among: [line("銀座", "東京都中央区")] + (1...14).map { line("銀座\($0)丁目", "東京都中央区") }), "a full list")
        // In other letters only with what lies around it: "Remote" is a town in Oregon.
        let remote = area("Remote", "Remote, OR, United States"), paris = area("Paris", "Paris, France")
        XCTAssertEqual(CardPlaceRule.verdict("Remote", [remote]), .nothing)
        XCTAssertEqual(CardPlaceRule.verdict("Paris", [paris]), .nothing)
        XCTAssertEqual(CardPlaceRule.verdict("Paris, France", [paris]), .area(paris))
        XCTAssertEqual(CardPlaceRule.verdict("Paris, Texas", [paris]), .nothing)
    }

    /// A prefecture, a state, an island, a country: nobody goes to its middle, whatever the list says. The city of the same name has a map when
    /// it is the city that the service means.
    func testAnAreaMuchWiderThanTheMap() {
        func area(_ name: String, _ address: String, _ isWide: Bool) -> CardPlaceFind {
            CardPlaceFind(name: name, address: address, category: nil, coordinate: CardCoordinate(latitude: 35, longitude: 138)!, isWide: isWide)
        }
        for (typed, name, address) in [("静岡", "静岡県", "静岡県"), ("静岡県", "静岡県", "静岡県"), ("東京都", "東京都", "東京都"), ("邑智郡", "邑智郡", "島根県邑智郡"), ("Orange County, CA", "Orange County", "Orange County, CA, United States"),
                                       ("Maui, HI", "Maui", "Maui, HI, United States"), ("Tuscany, Italy", "Tuscany", "Tuscany, Italy")] {
            XCTAssertEqual(CardPlaceRule.verdict(typed, [area(name, address, true)]), .nothing, typed)
            XCTAssertFalse(CardPlaceRule.isOnlyArea(area(name, address, true), typed: typed, among: [.init(title: name, place: "")]), typed)
        }
        // A country's name is its whole address, and Singapore is no wider than a city.
        XCTAssertEqual(CardPlaceRule.verdict("シンガポール", [area("シンガポール", "シンガポール", false)]), .nothing)
        // The quarter 「博多駅」 is not the station.
        XCTAssertEqual(CardPlaceRule.verdict("博多駅", [area("博多駅", "福岡県福岡市, 博多駅", false)]), .nothing)
        let city = area("静岡市", "静岡県静岡市", false)
        XCTAssertEqual(CardPlaceRule.verdict("静岡市", [city]), .place(city.coordinate))
        XCTAssertEqual(CardPlaceRule.verdict("静岡", [city]), .area(city))
        // The city stands behind the prefecture: two places, and the first one is not meant.
        XCTAssertEqual(CardPlaceRule.verdict("静岡", [area("静岡県", "静岡県", true), city]), .area(city))
    }

    /// On some phones in Japanese half of the list's lines have their towns in Latin letters: read, they are the same ones or others.
    func testTheTownsOfAListInLatinLetters() {
        for (address, line, isAlone) in [("愛知県名古屋市中村区, 名駅", "Meieki, Nakamura, Nagoya, Aichi, Japan", true), ("愛知県名古屋市中区, 栄", "Sakae, Naka, Nagoya, Aichi, Japan", true),
                                         ("東京都新宿区, 新宿", "Shinjuku, Shinjuku, Tokyo, Japan", true), ("北海道札幌市北区, 北6条西", "Kita, Sapporo, Hokkaido, Japan", true),
                                         ("神奈川県足柄下郡箱根町, 湯本", "Yumoto, Hakone, Ashigarashimo-Gun, Kanagawa, Japan", true), ("三重県四日市市, 本町", "Honmachi, Yokkaichi, Mie, Japan", true),
                                         ("福岡県福岡市博多区, 博多駅中央街", "Hakataekichuogai, Hakata, Fukuoka, Fukuoka, Japan", true),
                                         ("福島県福島市, 栄町", "Fukushima, Fukushima, Osaka, Osaka, Japan", false), ("東京都中野区, 中野", "Nakano, Nakano, Nagano, Japan", false),
                                         ("三重県松阪市, 京町", "Kyomachi, Tsu, Mie, Japan", false), ("岩手県北上市, 大通り", "Odori, Kita, Iwate, Japan", false), ("愛知県名古屋市中村区, 名駅", "Aichi, Japan", false), ("愛知県名古屋市中村区, 名駅", "Japan", false)] {
            let find = CardPlaceFind(name: "中央駅", address: address, category: "MKPOICategoryPublicTransport", coordinate: CardCoordinate(latitude: 35, longitude: 137)!)
            XCTAssertEqual(CardPlaceRule.isAlone(find, among: [.init(title: "中央駅", place: line)]), isAlone, "\(address): \(line)")
            // One more of that name in another town: two places.
            XCTAssertFalse(CardPlaceRule.isAlone(find, among: [.init(title: "中央駅", place: line), .init(title: "中央駅", place: "Chuo, Chuo, Chiba, Chiba, Japan")]), address)
        }
    }

    // MARK: Letters

    func testNamesAreComparedWithoutTheirSmallDifferences() {
        for (one, other) in [("ＮＨＫホール", "NHKホール"), ("東京国際フォーラム　ホールＡ", "東京国際フォーラム ホールA"), ("BLUE NOTE TOKYO", "Blue Note Tokyo"),
                             ("Musée d’Orsay", "musee d'orsay"), ("ｻﾝﾄﾘｰﾎｰﾙ", "サントリーホール"), ("上海虹桥站", "上海虹橋站"), ("Friedrichstraße", "Friedrichstrasse")] {
            XCTAssertEqual(CardPlaceRule.fold(one), CardPlaceRule.fold(other), one)
        }
        for (one, other) in [("ハハ", "パパ"), ("がくや", "かくや"), ("第1会議室", "第2会議室"), ("東京駅", "京都駅")] {
            XCTAssertNotEqual(CardPlaceRule.fold(one), CardPlaceRule.fold(other), one)
        }
    }

    // MARK: The answers

    private static let answers = """
    # 東京都新宿区西新宿2-8-1 -> map
    ? 東京都新宿区西新宿2-8-1
    = 西新宿2丁目8-1 | 〒160-0023, 東京都新宿区, 西新宿2丁目8-1 | - | 35.6895 | 139.6917
    # 東京都港区芝公園四丁目2番8号 -> map
    ? 東京都港区芝公園四丁目2番8号
    = 芝公園4丁目2-8 | 〒105-0011, 東京都港区, 芝公園4丁目2-8 | - | 35.6586 | 139.7455
    # 札幌市北区北6条西4丁目 -> map
    ? 札幌市北区北6条西4丁目
    = 北6条西4丁目 | 北海道札幌市北区, 北6条西4丁目 | - | 43.0688 | 141.3492
    # 東京都中央区銀座4-6-16 三越 -> map
    ? 東京都中央区銀座4-6-16
    = 銀座4丁目6-16 | 〒104-0061, 東京都中央区, 銀座4丁目6-16 | - | 35.6714 | 139.7657
    # 会議室B 東京都新宿区西新宿2-8-1 -> map
    ? 東京都新宿区西新宿2-8-1
    = 西新宿2丁目8-1 | 〒160-0023, 東京都新宿区, 西新宿2丁目8-1 | - | 35.6895 | 139.6917
    # 東京駅⏎日本、〒100-0005 東京都千代田区丸の内1丁目9番1号 -> map
    ? 東京都千代田区丸の内1丁目9番1号
    = 丸の内1丁目9-1 | 〒100-0005, 東京都千代田区, 丸の内1丁目9-1 | - | 35.6806 | 139.7655
    # 会議室 3⏎東京都千代田区丸の内1-9-1 -> map
    ? 東京都千代田区丸の内1-9-1
    = 丸の内1丁目9-1 | 〒100-0005, 東京都千代田区, 丸の内1丁目9-1 | - | 35.6806 | 139.7655
    # Unter den Linden 77, 10117 Berlin -> map
    ? Unter den Linden 77, 10117 Berlin
    = Unter den Linden 77 | Unter den Linden 77, 市内中心部, 10117 ベルリン, ドイツ | - | 52.5161 | 13.3800
    # 10 Downing Street, London -> map
    ? 10 Downing Street, London
    = 10 Downing Street | 10 Downing Street, London, SW1A 2AA, イングランド | - | 51.5035 | -0.1277
    + 10 Downing Street, London
    - 10 Downing Street | London SW1A, イングランド
    - 10 Downing Street | Qonce, 東ケープ, 南アフリカ共和国
    # 品川インターシティ 港区港南2-15-2 -> map
    ? 港区港南2-15-2
    = 港南2丁目15-2 | 〒108-0075, 東京都港区, 港南2丁目15-2 | - | 35.6270 | 139.7420
    + 港区港南2-15-2
    - 港南2-15-2 | 東京都港区
    - 港南ハイツ南市岡2丁目13-3 | 大阪府大阪市港区
    - 市営港南荘3棟稲永2丁目4-3 | 愛知県名古屋市港区
    # 京都市中京区寺町通御池上る上本能寺前町488 -> map
    ? 京都市中京区寺町通御池上る上本能寺前町488
    = 上本能寺前町488 | 〒604-0925, 京都府京都市中京区, 上本能寺前町488 | - | 35.0116 | 135.7681
    # 中央区日本橋1-12-10 -> map
    ? 中央区日本橋1-12-10
    = 日本橋1丁目12-10 | 〒542-0073, 大阪府大阪市中央区, 日本橋1丁目12-10 | - | 34.6673 | 135.5087
    + 中央区日本橋1-12-10
    - 日本橋1-12-10 | 大阪府大阪市中央区
    - 日本橋室町1-12-10 | 東京都中央区
    - 日本橋人形町1-12-10 | 東京都中央区
    # 府中市府中町1-10-1 -> map
    ? 府中市府中町1-10-1
    = 府中町1丁目10-1 | 〒183-0055, 東京都府中市, 府中町1丁目10-1 | - | 35.6735 | 139.4808
    + 府中市府中町1-10-1
    - 府中町1-10-1 | 大阪府和泉市
    - 府中町1-10-1 | 東京都府中市
    - 府中町1-10-10 | 大阪府和泉市
    # 西区みなとみらい2-2-1 -> map
    ? 西区みなとみらい2-2-1
    = みなとみらい2丁目2-1 | 〒220-0012, 神奈川県横浜市西区, みなとみらい2丁目2-1 | - | 35.4548 | 139.6309
    + 西区みなとみらい2-2-1
    - みなとみらい2-2-1 | 神奈川県横浜市西区
    - シズラーランドマークプラザ店 | 〒220-0012
    - ゴンチャ 横浜ランドマークプラザ店 | 〒220-0012, 神奈川県横浜市西区, みなとみらい2丁目2-1 ランドマークタワー ランドマークプラザ 1F
    # 美浜区中瀬2-1 -> map
    ? 美浜区中瀬2-1
    = 中瀬2丁目1 | 〒261-0023, 千葉県千葉市美浜区, 中瀬2丁目1 | - | 35.6469 | 140.0346
    + 美浜区中瀬2-1
    - 中瀬2-1 | 千葉県千葉市美浜区
    - 中瀬2-101 | 千葉県千葉市美浜区
    - 中瀬2-101-102 | 千葉県千葉市美浜区
    # 京都 -> map
    ? 京都
    = 京都市 | 京都府京都市 | - | 35.0117 | 135.7682
    + 京都
    - 京都府
    - 京都市 | 京都府
    - 京都御苑 | 京都府京都市上京区
    # 札幌市 -> map
    ? 札幌市
    = 札幌市 | 北海道札幌市 | - | 43.0620 | 141.3544
    # 大阪市北区 -> map
    ? 大阪市北区
    = 北区 | 大阪府大阪市北区 | - | 34.7054 | 135.5100
    # 中央区銀座 -> map
    ? 中央区銀座
    = 銀座 | 東京都中央区, 銀座 | - | 35.6717 | 139.7645
    + 中央区銀座
    - 銀座 | 東京都中央区
    - 銀座コリドー通り | 東京都中央区
    - 銀座通り | 熊本県熊本市
    # 三鷹 -> map
    ? 三鷹
    = 三鷹市 | 東京都三鷹市 | - | 35.6833 | 139.5598
    + 三鷹
    - 三鷹市 | 東京都
    - 三鷹第一ビル東園田町6丁目121-8 | 兵庫県尼崎市
    - 三鷹ダイカンプラザ下連雀3丁目9-6 | 東京都三鷹市
    # 愛知県芸術劇場 大ホール -> map
    ? 愛知県芸術劇場 大ホール
    = 愛知県芸術劇場 大ホール | 〒461-0005, 愛知県名古屋市東区, 東桜1丁目13-2 | Theater | 35.1709 | 136.9115
    ! 愛知県芸術劇場 大ホール
    - 愛知県芸術劇場 大ホール | 〒461-0005, 愛知県名古屋市東区, 東桜1丁目13-2
    - 愛知県芸術劇場 コンサートホール ビュッフェ | 〒461-0005, 愛知県名古屋市東区, 東桜1丁目13-2 1階席ホワイエ
    # ロームシアター京都 -> map
    ? ロームシアター京都
    = ロームシアター京都 | 〒606-8342, 京都府京都市左京区, 岡崎最勝寺町13 | Theater | 35.0139 | 135.7810
    ! ロームシアター京都
    - ロームシアター京都 | 〒606-8342, 京都府京都市左京区, 岡崎最勝寺町13
    - ロームシアター京都(京都会館)岡崎最勝寺町13 | 京都府京都市左京区
    - ファミリーマート ロームシアター京都店 | 〒606-8342, 京都府京都市左京区, 岡崎最勝寺町13 1F
    # 森ノ宮駅 -> map
    ? 森ノ宮駅
    = 森ノ宮駅 | 大阪府大阪市中央区, 森ノ宮中央 | PublicTransport | 34.6806 | 135.5340
    ! 森ノ宮駅
    - 森ノ宮駅 | 大阪府大阪市中央区, 森ノ宮中央
    - 森ノ宮駅 | 大阪府大阪市中央区, 大阪城
    - タイムズ 森ノ宮駅東 | 〒537-0025, 大阪府大阪市東成区, 中道1丁目2
    # 長野市大字鶴賀緑町1613 -> map
    ? 長野市大字鶴賀緑町1613
    = 鶴賀緑町1613 | 〒380-0813, 長野県長野市, 鶴賀緑町1613 | - | 36.6478 | 138.1946
    # 東京タワー -> map
    ? 東京タワー
    = 東京タワー | 〒105-0011, 東京都港区, 芝公園4丁目2-8 | Landmark | 35.6586 | 139.7455
    ! 東京タワー
    - 東京タワー | 2-8, Shibakoen 4-Chōme, Minato, Tokyo, Japan 105-0011
    - 東京タワー | 9, Shimazakicho, Tsu, Mie, Japan 514-0002
    - ザ･プリンス パークタワー東京 | 〒105-8563
    # 清水寺 -> none
    ? 清水寺
    = 清水寺 | 〒605-0862, 京都府京都市東山区, 清水1丁目294 | Landmark | 34.9948 | 135.7850
    ! 清水寺
    - 清水寺 | 〒605-0862, 京都府京都市東山区, 清水1丁目294
    - 清水寺 | 〒543-0061, 大阪府大阪市天王寺区, 伶人町5-8
    - 清水寺 本堂舞台 | 〒605-0862, 京都府京都市東山区, 清水1丁目294
    - 清水寺 | 〒673-1402, 兵庫県加東市, 平木1194
    # 台北101 -> map
    ? 台北101
    = 台北101 | 110615台灣台北市信義區信義路五段7號 | Landmark | 25.0336 | 121.5648
    ! 台北101
    - 台北101 | No. 7 Xinyi Rd Sec 5, Xinyi District, Taipei City 110615, Taiwan
    - 生駒台北101 | 奈良県生駒市
    - 台北101 | 〒162-0801
    # 赤崁樓 -> map
    ? 赤崁樓
    = 赤崁樓 | 700006台灣台南市中西區民族路二段212號 | Landmark | 22.9974 | 120.2026
    ! 赤崁樓
    - 赤崁樓 | 700006台灣台南市中西區民族路二段212號
    - 赤崁樓 | 700台灣臺南市中西區民族路二段212號
    - 赤崁樓 | 700台灣臺南市中西區
    # 城隍庙 -> none
    ? 城隍庙
    = 城隍庙 | 中国上海市黄浦区方浜中路249号 | Landmark | 31.2280 | 121.4879
    ! 城隍庙
    - 城隍庙 | 402台灣臺中市南區合作街94巷50號
    - 城隍庙街 | 中国山东邹城
    # Old Town Hall -> none
    ? Old Town Hall
    = Old Town Hall | Kranzlmarkt 1, 5020 Salzburg, Austria | Landmark | 47.8001 | 13.0447
    = Altes Rathaus | Marienplatz 15, 80331 Munich, Germany | Landmark | 48.1368 | 11.5770
    ! Old Town Hall
    - Old Town Hall | 611 Old Post Rd, Fairfield, CT  06824, United States
    - Old Town Hall | Kranzlmarkt 1, 5020 Salzburg, Österreich
    - Old Town Hall | Rathausplatz 2, 50667 Köln, Deutschland
    # Wasserturm -> none
    ? Wasserturm
    = Wasserturm | Friedrichsplatz, 68165 Mannheim, Deutschland | Landmark | 49.4840 | 8.4755
    ! Wasserturm
    - Wasserturm | Friedrichsplatz, 68165 Mannheim, Deutschland
    - Wasserturm Lüneburg | Am Wasserturm 1, 21335 Lüneburg, Deutschland
    - Wasserturm | Viersener Straße 115, 41063 Mönchengladbach, Deutschland
    # Plaza Mayor -> none
    ? Plaza Mayor
    = Plaza Mayor | Plaza Mayor, 28012 Madrid, España | Landmark | 40.4154 | -3.7074
    ! Plaza Mayor
    - Plaza Mayor | Plaza Mayor, 28012 Madrid, España
    - Plaza Mayor | Plaza Mayor, 8, 37002 Salamanca, España
    # 両国国技館 -> map
    ? 両国国技館
    = 両国国技館 | 〒130-0015, 東京都墨田区, 横網1丁目3-28 | Landmark | 35.6970 | 139.7934
    ! 両国国技館
    - 両国国技館 | 〒130-0015, 東京都墨田区, 横網1丁目3-28
    - 両国国技館 売店 | 〒130-0015
    # 渋谷ヒカリエ 8F -> map
    ? 渋谷ヒカリエ 8F
    = 渋谷ヒカリエ | 〒150-8510, 東京都渋谷区, 渋谷2丁目21-1 | - | 35.6589 | 139.7035
    ! 渋谷ヒカリエ
    - 渋谷ヒカリエ | 〒150-8510, 東京都渋谷区, 渋谷2丁目21-1
    - 渋谷ヒカリエ渋谷2丁目21-1 | 東京都渋谷区
    # 名古屋駅 -> map
    ? 名古屋駅
    = 名古屋駅 | 愛知県名古屋市中村区, 名駅 | PublicTransport | 35.1708 | 136.8820
    ! 名古屋駅
    - 名古屋駅 | 愛知県名古屋市中村区, 名駅
    - 名古屋駅 | 愛知県名古屋市中村区, 則武
    # 新横浜駅 -> map
    ? 新横浜駅
    = 新横浜駅 | 神奈川県横浜市港北区, 篠原町 | PublicTransport | 35.5072 | 139.6174
    = 新横浜駅 | 神奈川県横浜市港北区, 新横浜 | PublicTransport | 35.5090 | 139.6172
    ! 新横浜駅
    - 新横浜駅 | 神奈川県横浜市港北区, 新横浜
    - 新横浜駅 | 神奈川県横浜市港北区, 篠原町
    - 新横浜駅 | 〒222-0026
    # 三ノ宮駅 -> map
    ? 三ノ宮駅
    = 三ノ宮駅 | 兵庫県神戸市中央区, 布引町 | PublicTransport | 34.6946 | 135.1948
    ! 三ノ宮駅
    - 三ノ宮駅 | 兵庫県神戸市中央区, 布引町
    - 三ノ宮駅 東口 | 兵庫県神戸市中央区, 布引町
    # 広島駅 -> map
    ? 広島駅
    = 広島駅 | 広島県広島市南区, 松原町 | PublicTransport | 34.3987 | 132.4750
    ! 広島駅
    - 広島駅 | 広島県広島市南区, 松原町
    - 広島駅 | 広島県広島市南区, 松原町
    # 品川駅 -> map
    ? 品川駅
    = 品川駅 | 東京都港区, 港南 | PublicTransport | 35.6283 | 139.7388
    ! 品川駅
    - 品川駅 | 東京都港区, 港南
    - 品川駅 港南口 | 〒108-0075, 東京都港区, 港南2丁目1-78
    # 羽田空港 -> map
    ? 羽田空港
    = 羽田空港 | 〒144-0041, 東京都大田区, 羽田空港 | Nightlife | 35.5485 | 139.7834
    ! 羽田空港
    - 羽田空港
    - 羽田空港第3ターミナル | Hanedakuko, Ota, Tokyo, Japan
    # 北海道大学病院 -> map
    ? 北海道大学病院
    = 北海道大学病院 | 〒060-8648, 北海道札幌市北区, 北14条西5丁目 | Hospital | 43.0775 | 141.3444
    ! 北海道大学病院
    - 北海道大学病院 | 〒060-8648, 北海道札幌市北区, 北14条西5丁目
    - 北海道大学病院第二駐車場 | 〒060-0814, 北海道札幌市北区, 北14条西6丁目8
    # 東京女子医科大学病院 -> map
    ? 東京女子医科大学病院
    = 東京女子医科大学病院 | 〒162-8666, 東京都新宿区, 河田町8-1 | Hospital | 35.6988 | 139.7206
    ! 東京女子医科大学病院
    - 東京女子医科大学病院 | 〒162-8666, 東京都新宿区, 河田町8-1
    - タリーズ 東京女子医科大学病院店 | 〒162-0054, 東京都新宿区, 河田町8-1
    # サントリーホール -> map
    ? サントリーホール
    = サントリーホール | 〒107-8403, 東京都港区, 赤坂1丁目13-1 | Theater | 35.6667 | 139.7414
    ! サントリーホール
    - サントリーホール | 〒107-8403, 東京都港区, 赤坂1丁目13-1
    - サントリーホールディングス | 〒530-0004, 大阪府大阪市北区, 堂島浜2丁目1-40
    # 東京文化会館 -> map
    ? 東京文化会館
    = 東京文化会館 | 〒110-8716, 東京都台東区, 上野公園5-45 | MusicVenue | 35.7142 | 139.7757
    ! 東京文化会館
    - 東京文化会館 | 〒110-8716, 東京都台東区, 上野公園5-45
    - 東京文化会館 大ホール | 〒110-8716, 東京都台東区, 上野公園5-45
    # 幕張メッセ -> map
    ? 幕張メッセ
    = 幕張メッセ | 〒261-8550, 千葉県千葉市美浜区, 中瀬2丁目1 | ConventionCenter | 35.6469 | 140.0346
    ! 幕張メッセ
    - 幕張メッセ | 〒261-8550
    - 幕張メッセ 東2ゲート | 〒261-0023, 千葉県千葉市美浜区, 中瀬2丁目1
    - 幕張メッセ | 〒261-8550
    # 世田谷区役所 -> map
    ? 世田谷区役所
    = 世田谷区役所 | 〒154-8504, 東京都世田谷区, 世田谷4丁目21-27 | - | 35.6465 | 139.6532
    ! 世田谷区役所
    - 世田谷区役所通り | 東京都世田谷区
    - 世田谷区役所前支店 | 〒154-0023, 東京都世田谷区, 若林4丁目31-4 葛城ビル
    # 札幌市役所 -> map
    ? 札幌市役所
    = 札幌市役所 本庁舎 | 〒060-8611, 北海道札幌市中央区, 北1条西2丁目 | - | 43.0621 | 141.3544
    = 北ガスアリーナ札幌46 | 〒060-0034, 北海道札幌市中央区, 北4条東6丁目 | - | 43.0678 | 141.3635
    = 札幌市役所本庁舎食堂 | 〒060-0001, 北海道札幌市中央区, 北1条西2丁目1-7 | Restaurant | 43.0620 | 141.3544
    = 札幌市役所 レストラン ライラック | 〒060-0001, 北海道札幌市中央区, 北1条西 | Restaurant | 43.0621 | 141.3546
    ! 札幌市役所
    - 札幌市役所 本庁舎 | 〒060-8611, 北海道札幌市中央区, 北1条西2丁目
    - 札幌市役所本庁舎食堂 | 〒060-0001, 北海道札幌市中央区, 北1条西2丁目1-7
    # 京セラドーム大阪 -> map
    ? 京セラドーム大阪
    = 京セラドーム大阪(大阪ドーム) | 大阪府大阪市西区, 千代崎3丁目, 京セラドーム大阪(大阪ドーム) | - | 34.6693 | 135.4761
    ! 京セラドーム大阪
    - 京セラドーム大阪 | 〒550-0023, 大阪府大阪市西区, 千代崎3丁目中2-1
    - 京セラドーム大阪 アリーナ | 〒550-0023, 大阪府大阪市西区, 千代崎3丁目中2-1
    # 伊勢丹新宿店 -> map
    ? 伊勢丹新宿店
    = 伊勢丹 新宿店 | 〒160-0022, 東京都新宿区, 新宿3-14-1 | Store | 35.6916 | 139.7046
    ! 伊勢丹新宿店
    - 伊勢丹新宿店 | 〒160-0022, 東京都新宿区, 新宿3丁目14-1
    - 伊勢丹新宿店 | 〒160-0022
    - 伊勢丹 新宿店 | 〒160-0022, 東京都新宿区, 新宿3丁目14-1
    # 東京国際フォーラム ホールA -> map
    ? 東京国際フォーラム ホールA
    = 東京国際フォーラム ホールA | 〒100-0005, 東京都千代田区, 丸の内3丁目5-1 | Theater | 35.6774 | 139.7634
    ! 東京国際フォーラム ホールA
    # 旭山動物園 -> map
    ? 旭山動物園
    = 旭山動物園 | 〒078-8205, 北海道旭川市, 東旭川町倉沼 | Zoo | 43.7684 | 142.4795
    ! 旭山動物園
    - 旭山動物園 | 〒078-8205, 北海道旭川市, 東旭川町倉沼
    - 旭山動物園 西門 駐車場 | 北海道旭川市, 東旭川町
    # Empire State Building -> none
    ? Empire State Building
    = Empire State Building | 20 W 34th St, New York, NY  10118, United States | Landmark | 40.7484 | -73.9857
    ! Empire State Building
    - Empire State Building | 20 W 34th St, New York, NY  10118, United States
    - Empire State Building | Surat, GJ, India
    # Tower Bridge -> map
    ? Tower Bridge
    = Tower Bridge | 222 Tower Bridge Road, London, SE1 2UP, England | Landmark | 51.5055 | -0.0754
    ! Tower Bridge
    - Tower Bridge | 222 Tower Bridge Road, London, SE1 2UP, England
    - Tower Bridge Garage | 1289 Front St, Sacramento, CA  95814, United States
    # Brandenburger Tor, Berlin -> map
    ? Brandenburger Tor, Berlin
    = ブランデンブルグ門 | Pariser Platz 5, 10117 Berlin, Deutschland | Landmark | 52.5163 | 13.3777
    = Brandenburger Tor | Berlin, Deutschland | PublicTransport | 52.5166 | 13.3818
    ! Brandenburger Tor, Berlin
    - Brandenburger Tor | Berlin, Deutschland
    - Grundschule am Brandenburger Tor | Wilhelmstraße 52, Mitte, 10117 Berlin, Deutschland
    - ブランデンブルグ門 | Pariser Platz 5, 10117 Berlin, Deutschland
    @ 52.5166 | 13.3818
    # 221B Baker Street -> none
    ? 221B Baker Street
    = 221B Baker Street | 221 Baker Street, London, NW1 6XE, England | Landmark | 51.5238 | -0.1585
    ! 221B Baker Street
    - 221B Baker Street | 221 Baker Street, London, NW1 6XE, England
    - 221B Baker Street | Dalyston, VIC, Australia
    # 会議室 3 -> none
    ? 会議室 3
    = 難波御堂筋ホール | 〒542-0076, 大阪府大阪市中央区, 難波4丁目2-1 難波御堂筋ビルディング8F | - | 34.6665 | 135.4998
    = マイドームおおさか | 〒540-0029, 大阪府大阪市中央区, 本町橋2-5 マイドームおおさか | - | 34.6848 | 135.5115
    # 会議室A -> none
    ? 会議室A
    = 難波御堂筋ホール | 〒542-0076, 大阪府大阪市中央区, 難波4丁目2-1 難波御堂筋ビルディング8F | - | 34.6665 | 135.4998
    = AP 大阪茶屋町 | 〒530-0013, 大阪府大阪市北区, 茶屋町1-27, ABC-MART梅田ビル 8F | - | 34.7048 | 135.5000
    # ルーム1 -> none
    ? ルーム1
    = ルーム・1 | 〒665-0864, 兵庫県宝塚市, 泉町27-10, ルーム・1 | - | 34.8105 | 135.3698
    # 実家 -> none
    ? 実家
    = 実家 | 〒651-1245, 兵庫県神戸市北区, 谷上東町1-1 谷上SHビル 1F | Restaurant | 34.7615 | 135.1707
    # 未定 -> none
    ? 未定
    = 未定 | 〒601-8412, 京都府京都市南区, 西九条院町17 B1階 | Cafe | 34.9838 | 135.7559
    # オンライン -> none
    ? オンライン
    = カフェレスト オンライン | 〒481-0033, 愛知県北名古屋市, 西之保東屋敷30 | Cafe | 35.2446 | 136.8650
    = USAGI ONLINE 心斎橋パルコ店 | 〒542-0085, 大阪府大阪市中央区, 心斎橋筋1丁目8-3 心斎橋PARCO 4F | Store | 34.6738 | 135.5010
    = 北浜オンライン薬局 | 〒541-0048, 大阪府大阪市中央区, 瓦町2丁目1-13 | Pharmacy | 34.6863 | 135.5057
    = オンライントラベル | 〒531-0074, 大阪府大阪市北区, 本庄東1丁目18-14, アシスト・90 2F | - | 34.7122 | 135.5084
    # Zoom -> none
    ? Zoom
    # FaceTime -> none
    ? FaceTime
    = FaceTime | улица Скосырева, 5, Волгоград, Волгоградская область, Россия, 400066 | - | 48.7101 | 44.4958
    # 本社 -> none
    ? 本社
    = 島本町 | 大阪府三島郡島本町 | - | 34.8834 | 135.6628
    # 渋谷オフィス -> none
    ? 渋谷オフィス
    = 渋谷ソラスタ | 〒150-0043, 東京都渋谷区, 道玄坂1丁目21-1 | - | 35.6563 | 139.6965
    = 渋谷オフィス | 〒150-0002, 東京都渋谷区, 渋谷2丁目7-14, 中村ビル | - | 35.6605 | 139.7078
    # 渋谷ヒカリエ 11階 ヒカリエホール -> none
    ? 渋谷ヒカリエ 11階 ヒカリエホール
    = 渋谷町 | 奈良県天理市, 渋谷町 | - | 34.5526 | 135.8499
    # 新宿 居酒屋 -> none
    ? 新宿 居酒屋
    = めだか | 〒160-0021, 東京都新宿区, 歌舞伎町1丁目3-6 1F | Restaurant | 35.6947 | 139.7035
    = 竹虎 本店 | 〒160-0021, 東京都新宿区, 歌舞伎町2丁目36-3 新宿アシベ 1F | Restaurant | 35.6958 | 139.7024
    # 静岡 -> none
    ? 静岡
    = 静岡県 | 静岡県 | - | 35.0572 | 138.0814 | wide
    # 静岡市 -> map
    ? 静岡市
    = 静岡市 | 静岡県静岡市 | - | 34.9752 | 138.3832
    # 奈良県 -> none
    ? 奈良県
    = 奈良県 | 奈良県 | - | 34.2747 | 135.8802 | wide
    # 北海道 -> none
    ? 北海道
    = 北海道 | 北海道 | - | 43.4323 | 142.9176 | wide
    # シンガポール -> none
    ? シンガポール
    = シンガポール | シンガポール | - | 1.3044 | 103.8246
    # 博多駅 -> map
    ? 博多駅
    = 博多駅 | 福岡県福岡市博多区, 博多駅中央街 | PublicTransport | 33.5901 | 130.4207
    ! 博多駅
    - 博多駅 | 福岡県福岡市
    - 博多駅 | Hakataeki Chuogai, Hakata, Fukuoka, Fukuoka, Japan
    - 博多駅 筑紫口 | Hakataekichuogai, Hakata, Fukuoka, Fukuoka, Japan
    - 博多もつ鍋 おおやま大阪駅 | 〒530-0001
    - アパホテル 博多駅筑紫口 CENTRAL棟 | 〒812-0013, 福岡県福岡市博多区, 博多駅東1丁目14-1 CENTRAL棟
    - 博多もつ鍋 おおやま 梅田茶屋町 | 〒530-0012
    # 銀座 -> none
    ? 銀座
    = 銀座 | 東京都中央区, 銀座 | - | 35.6717 | 139.7645
    + 銀座
    - 銀座 | 東京都中央区
    - 銀座ハイツ昭和町3丁目3-25 | 大阪府大阪市阿倍野区
    - 銀座町 | 京都府京都市伏見区
    - 銀座橋プラザマンション大利町10-14 | 大阪府寝屋川市
    - 銀座町 | 静岡県熱海市
    - ルミエール銀座林寺3丁目3-5 | 大阪府大阪市生野区
    - 銀座THビル銀座7丁目13-20 | 東京都中央区
    - 銀座NSビル銀座3丁目7-16 | 東京都中央区
    - 銀座GTビル銀座2丁目14-2 | 東京都中央区
    - 銀座7ビル銀座7丁目14-14 | 東京都中央区
    - 銀座YKビル銀座5丁目10-9 | 東京都中央区
    - 銀座USB銀座5丁目14-17 | 東京都中央区
    - 銀座DTビル銀座1丁目10-3 | 東京都中央区
    - 銀座ウエストビル銀座6丁目2-6 | 東京都中央区
    - 銀座オオイビル銀座2丁目10-5 | 東京都中央区
    # 大阪 -> none
    ? 大阪
    = 大阪市 | 大阪府大阪市 | - | 34.6937 | 135.5022
    + 大阪
    - 大阪駅 | 〒530-0001, 大阪府大阪市北区, 梅田3丁目1-1
    - 大阪難波 | 大阪府大阪市中央区, 難波
    - 大阪城 | 〒540-0002, 大阪府大阪市中央区, 大阪城1-1
    - 大阪市 | 大阪府
    - 大阪府
    - 大阪梅田駅 | 大阪府大阪市北区, 芝田
    - 大阪港 | 大阪府
    - 大阪グリコ | 〒542-0071, 大阪府大阪市中央区, 道頓堀1丁目10-4
    - 大阪城 | 大阪府大阪市中央区
    - 東大阪市 | 大阪府
    - 大阪狭山市 | 大阪府
    - 大阪梅田駅 | 大阪府大阪市北区, 梅田
    - 大阪府立国際会議場(グランキューブ大阪) | 〒530-0005, 大阪府大阪市北区, 中之島5丁目3-51
    - 大阪ドーム | 〒550-0023, 大阪府大阪市西区, 千代崎3丁目中2-1
    - 大阪金物会館北堀江3丁目4-19 | 大阪府大阪市西区
    # 中央区 -> none
    ? 中央区
    = 中央区 | 大阪府大阪市中央区 | - | 34.6811 | 135.5099
    + 中央区
    - 中央区 | 兵庫県神戸市
    - 中央区 | 大阪府大阪市
    - 中央区 | 静岡県浜松市
    # 丸の内1-9-1 -> none
    ? 丸の内1-9-1
    = 丸の内1丁目9-1 | 〒460-0002, 愛知県名古屋市中区, 丸の内1丁目9-1 | - | 35.1746 | 136.8959
    # 福島駅 -> none
    ? 福島駅
    = 福島駅 | 大阪府大阪市福島区, 福島 | PublicTransport | 34.6971 | 135.4865
    = 福島駅 | 大阪府大阪市福島区, 福島 | PublicTransport | 34.6961 | 135.4883
    ! 福島駅
    - 福島駅 | 大阪府大阪市福島区, 福島
    - 福島駅 | 大阪府大阪市福島区, 福島
    - 福島駅 | 福島県福島市, 栄町
    # 大久保駅 -> none
    ? 大久保駅
    = 大久保駅 | 兵庫県明石市, 大久保町 | PublicTransport | 34.6819 | 134.9392
    = 大久保駅 | 京都府宇治市, 広野町 | PublicTransport | 34.8747 | 135.7770
    # 大宮駅 -> none
    ? 大宮駅
    = 大宮駅 | 埼玉県さいたま市大宮区, 錦町 | PublicTransport | 35.9065 | 139.6230
    ! 大宮駅
    - 大宮駅 | 埼玉県さいたま市大宮区, 錦町
    - 大宮駅 | 京都府京都市中京区, 錦大宮町
    - 大宮駅 | 埼玉県さいたま市大宮区, 錦町
    # 府中駅 -> none
    ? 府中駅
    = なんば・大阪難波駅 | 大阪府大阪市中央区, 難波 | PublicTransport | 34.6672 | 135.5004
    = 和泉府中駅 | 大阪府和泉市, 府中町 | PublicTransport | 34.4881 | 135.4239
    # 市役所前駅 -> none
    ? 市役所前駅
    = 市役所前駅 | 広島県広島市中区, 大手町 | PublicTransport | 34.3858 | 132.4544
    ! 市役所前駅
    - 京都市役所前駅 | 京都府京都市中京区, 下丸屋町
    - 市役所前駅 | 広島県広島市中区, 大手町
    - 市役所前駅 | 和歌山県御坊市, 薗
    - 市役所前駅 | 長野県長野市, 鶴賀
    # 京都駅 -> none
    ? 京都駅
    = 京都市 | 京都府京都市 | - | 35.0117 | 135.7682
    # 丸ビル -> none
    ? 丸ビル
    = 丸ビル | 〒100-6390, 東京都千代田区, 丸の内2丁目4-1 | - | 35.6810 | 139.7638
    # 歌舞伎座 -> none
    ? 歌舞伎座
    = 大阪新歌舞伎座 | 〒543-0001, 大阪府大阪市天王寺区, 上本町6丁目5-13, 上本町YUFURA 6階-8階 | Theater | 34.6648 | 135.5197
    # 明治記念館 -> none
    ? 明治記念館
    = 明治記念館 | 〒107-8507, 東京都港区, 元赤坂2丁目2-23 | - | 35.6780 | 139.7220
    # 中央病院 -> none
    ? 中央病院
    = 大阪中央病院 | 〒530-0001, 大阪府大阪市北区, 梅田3丁目3-30 | Hospital | 34.6990 | 135.4912
    = 尼崎中央病院 | 尼崎中央病院, 〒661-0976, 兵庫県尼崎市, 潮江1丁目12-1 | Hospital | 34.7338 | 135.4339
    = 大和中央病院 | 〒557-0025, 大阪府大阪市西成区, 長橋1丁目2-7 | Hospital | 34.6480 | 135.4970
    # 赤十字病院 -> none
    ? 赤十字病院
    = 多可赤十字病院 | 多可赤十字病院, 〒679-1114, 兵庫県多可郡多可町, 中区岸上280 | Hospital | 35.0548 | 134.9226
    = One Park 姫路赤十字病院南 | 〒670-0063, 兵庫県姫路市, 下手野1丁目9-5 | Parking | 34.8423 | 134.6468
    = 赤十字病院 | 福井県福井市, 月見 | PublicTransport | 36.0479 | 136.2134
    = ローソン銀行 京都第一赤十字病院共同出張所 | 〒605-0981, 京都府京都市東山区, 本町15丁目749 | ATM | 34.9810 | 135.7727
    ! 赤十字病院
    - 大阪赤十字病院 | 〒543-8555, 大阪府大阪市天王寺区, 筆ケ崎町5-30
    - 赤十字病院寮阿武野1丁目3-1 | 大阪府高槻市
    # 市民会館 -> none
    ? 市民会館
    = 寝屋川市立市民会館 | 〒572-0848, 大阪府寝屋川市, 秦町41-1 | Theater | 34.7629 | 135.6315
    = 大東市立 市民会館(キラリエホール) | 〒574-0076, 大阪府大東市, 曙町4-6 | - | 34.7110 | 135.6249
    = 西宮市民会館 (アミティ・ベイコムホール) | 〒662-0918, 兵庫県西宮市, 六湛寺町10-11 | Theater | 34.7371 | 135.3416
    # 八坂神社 -> none
    ? 八坂神社
    = 八坂神社 | 〒605-0073, 京都府京都市東山区, 祇園町北側625 | - | 35.0037 | 135.7786
    = 難波八阪神社 | 〒556-0016, 大阪市浪速区, 元町2-9-19 | - | 34.6616 | 135.4967
    # City Hall -> none
    ? City Hall
    = City Hall | City Hall, フィラデルフィア, PA, アメリカ合衆国 | - | 39.9526 | -75.1638
    # City Hall Station -> none
    ? City Hall Station
    = City Hall Station | Singapore | PublicTransport | 1.2930 | 103.8526
    ! City Hall Station
    - Hall Station | ユニオンシティ, CA, アメリカ合衆国
    - 15th St/City Hall | Philadelphia, PA, United States
    # Meeting Room 1 -> none
    ? Meeting Room 1
    = Meeting Room 1 | 299 ซอยเจริญนคร 5 ถนนเจริญนคร แขวงคลองต้นไทร เขตคลองสาน กรุงเทพมหานคร 10600 ประเทศไทย | - | 13.7259 | 100.5100
    # Room 301 -> none
    ? Room 301
    = Room 301 | شارع العروبة 710b، ‏الشارقة، ‏الإمارات العربية المتحدة | - | 25.3624 | 55.3893
    # Conference Room B -> none
    ? Conference Room B
    = Conference Room | 12181 Bluff Creek Dr, Unit A1, Playa Vista, CA 90094, United States | Restaurant | 33.9787 | -118.4054
    # Penn Station -> none
    ? Penn Station
    = Penn Station | Baltimore, MD, United States | PublicTransport | 39.3076 | -76.6150
    ! Penn Station
    - Penn Station | New York, NY, United States
    - Penn Station | サンディエゴ, CA, アメリカ合衆国
    # Allianz Arena -> none
    ? Allianz Arena
    = アリアンツ アレーナ | Franz-Beckenbauer-Platz 5, 80939 München, Deutschland | Stadium | 48.2188 | 11.6246
    = Allianz Arena | LEGOLAND Allee 1, 89312 Günzburg, Deutschland | AmusementPark | 48.4241 | 10.3011
    ! Allianz Arena
    - Allianz Arena | LEGOLAND Allee 1, 89312 Günzburg, Deutschland
    - Allianz Arena Eingang Süd | Franz-Beckenbauer-Platz 25, 80939 München, Deutschland
    - Allianz arena | Hənifə Ələsgərov küçəsi, Bakı, Azərbaycan
    # Deutsches Museum -> none
    ? Deutsches Museum
    = ドイツ博物館 | Museumsinsel 1, 80538 München, Deutschland | Museum | 48.1300 | 11.5830
    = Deutsches Museum | Karlstraße 4, 90403 Nürnberg, Deutschland | Museum | 49.4538 | 11.0747
    ! Deutsches Museum
    - Deutsches Museum | ミュンヘン, ババリア, ドイツ
    - Deutsches Museum | Karlstraße 4, 90403 Nürnberg, Deutschland
    # Hauptbahnhof -> none
    ? Hauptbahnhof
    = Hauptbahnhof | Mainz, Rheinland-Pfalz, Deutschland | PublicTransport | 50.0017 | 8.2582
    = Hauptbahnhof | Darmstadt, Hessen, Deutschland | PublicTransport | 49.8723 | 8.6316
    = Köln Hauptbahnhof | Köln, Nordrhein-Westfalen, Deutschland | PublicTransport | 50.9433 | 6.9583
    # 시청 -> none
    ? 시청
    = 宍粟市 | 兵庫県宍粟市 | - | 35.0045 | 134.5495
    # 人民公园 -> none
    ? 人民公园
    = 人民公园 | 人民公园, 中国天津市 | - | 39.1039 | 117.2106
    # 待定 -> none
    ? 待定
    = To Be Suites | Calle Fernando Montes de Oca 36, Condesa, 06140 Cuauhtémoc, CDMX, México | Hotel | 19.4126 | -99.1742
    # 中央区日本橋1-4-1 -> none
    ? 中央区日本橋1-4-1
    = 日本橋1丁目4-1 | 〒103-0027, 東京都中央区, 日本橋1丁目4-1 | - | 35.6826 | 139.7746
    + 中央区日本橋1-4-1
    - 日本橋1-4-1 | 大阪府大阪市中央区
    - 日本橋1-4-1 | 東京都中央区
    - 日本橋1-4-15 | 大阪府大阪市中央区
    # 中央区中央2-11-15 -> none
    ? 中央区中央2-11-15
    = 中央2丁目11-15 | 〒430-0929, 静岡県浜松市中央区, 中央2丁目11-15 | - | 34.7088 | 137.7389
    + 中央区中央2-11-15
    - 中央2-11-15 | 大阪府大阪市城東区
    - 中央2-11-15 | 神奈川県相模原市中央区
    - 中央2-11-15 | 静岡県浜松市中央区
    # 中央区中央3-2-1 -> none
    ? 中央区中央3-2-1
    = 中央3丁目2-1 | 〒430-0929, 静岡県浜松市中央区, 中央3丁目2-1 | - | 34.7086 | 137.7396
    + 中央区中央3-2-1
    - 南船場3-2-1 | 大阪府大阪市中央区
    - 難波3-2-19 | 大阪府大阪市中央区
    - 難波3-2-17 | 大阪府大阪市中央区
    # 西区中央1-1-1 -> none
    ? 西区中央1-1-1
    = 中央1丁目1-1 | 〒220-0051, 神奈川県横浜市西区, 中央1丁目1-1 | - | 35.4533 | 139.6178
    + 西区中央1-1-1
    - 中央1-1-1 | 神奈川県横浜市西区
    - 上本町西1-1-12 | 大阪府大阪市中央区
    - 中央1-1-12 | 神奈川県横浜市西区
    - 中央1-1-11 | 神奈川県横浜市西区
    - 中央1-1-10 | 神奈川県横浜市西区
    - 中央1-1-15 | 神奈川県横浜市西区
    - 中央1-1-13 | 神奈川県横浜市西区
    - 中央1-1-14 | 神奈川県横浜市西区
    - 上本町西1-1-1 | 大阪府大阪市中央区
    - 上本町西1-1-19 | 大阪府大阪市中央区
    - 上本町西1-1-10 | 大阪府大阪市中央区
    - 上本町西1-1-14 | 大阪府大阪市中央区
    - 上本町西1-1-18 | 大阪府大阪市中央区
    - 上本町西1-1-17 | 大阪府大阪市中央区
    - 上本町西1-1-16 | 大阪府大阪市中央区
    # 北区本町1-1-1 -> none
    ? 北区本町1-1-1
    = 島田本町1丁目1-1 | 〒700-0033, 岡山県岡山市北区, 島田本町1丁目1-1 | - | 34.6630 | 133.9142
    # 中央区本町2-1-1 -> none
    ? 中央区本町2-1-1
    = 本町東2丁目1-1 | 〒338-0003, 埼玉県さいたま市中央区, 本町東2丁目1-1 | - | 35.8811 | 139.6268
    # 本町1-1-1 -> none
    ? 本町1-1-1
    = 本町1丁目1-1 | 〒541-0053, 大阪府大阪市中央区, 本町1丁目1-1 | - | 34.6836 | 135.5096
    # 府中 -> none
    ? 府中
    = 府中市 | 東京都府中市 | - | 35.6693 | 139.4777
    + 府中
    - 府中市 | 東京都
    - 府中市 | 広島県
    - 府中 | 和歌山県和歌山市
    # 府中市 -> none
    ? 府中市
    = 府中市 | 東京都府中市 | - | 35.6693 | 139.4777
    + 府中市
    - 府中市 | 東京都
    - 府中市 | 広島県
    - 府中市中須町東老人集会所中須町10-1 | 広島県府中市
    # 北区 -> none
    ? 北区
    = 北区 | 大阪府堺市北区 | - | 34.5655 | 135.5172
    + 北区
    - 北区 | 京都府京都市
    - 北区 | 兵庫県神戸市
    - 北区 | 大阪府大阪市
    - 北区 | 大阪府堺市
    # 横浜 -> none
    ? 横浜
    = 横浜市 | 神奈川県横浜市 | - | 35.4504 | 139.6342
    + 横浜
    - 横浜市 | 神奈川県
    - 横浜 | 高知県高知市
    - 横浜 | 福井県敦賀市
    # 天神 -> none
    ? 天神
    = 天神 | 大阪府池田市, 天神 | - | 34.8083 | 135.4407
    + 天神
    - 天神橋 | 大阪府大阪市北区
    - 天神崎 | 和歌山県田辺市
    - 天神 | 大阪府池田市
    - 天神 | 京都府長岡京市
    # 丸の内 -> none
    ? 丸の内
    = 丸の内町 | 兵庫県川西市, 丸の内町 | - | 34.8403 | 135.4179
    # 金沢 -> none
    ? 金沢
    = 金沢市 | 石川県金沢市 | - | 36.5611 | 136.6565
    + 金沢
    - 金沢市 | 石川県
    - 金沢ビル東小橋2丁目2-16 | 大阪府大阪市東成区
    - 金沢区 | 神奈川県横浜市
    # 三田 -> none
    ? 三田
    = 三田市 | 兵庫県三田市 | - | 34.8900 | 135.2254
    + 三田
    - 三田市 | 兵庫県
    - 三田 | 三重県伊賀市
    - 三田 | 神奈川県厚木市
    # パリ -> none
    ? パリ
    = パリ | パリ, フランス | - | 48.8568 | 2.3511
    # 住吉駅 -> none
    ? 住吉駅
    = 住吉駅 | 兵庫県神戸市東灘区, 住吉本町 | PublicTransport | 34.7197 | 135.2622
    ! 住吉駅
    - 住吉駅 | 兵庫県神戸市東灘区, 住吉本町
    - 住吉駅 | 兵庫県神戸市東灘区, 住吉宮町
    - 住吉駅 | 東京都江東区, 住吉
    # 赤坂駅 -> none
    ? 赤坂駅
    = 赤坂駅 | 東京都港区, 赤坂 | PublicTransport | 35.6722 | 139.7364
    ! 赤坂駅
    - 赤坂駅 | 東京都港区, 赤坂
    - 赤坂駅前ハーモニービル大名2丁目3-9 | 福岡県福岡市中央区
    - 赤坂駅 | 山梨県都留市, 四日市場
    # 大手町駅 -> none
    ? 大手町駅
    = 大手町駅 | 東京都千代田区, 大手町 | PublicTransport | 35.6867 | 139.7651
    ! 大手町駅
    - 大手町駅 | 東京都千代田区, 大手町
    - 大手町駅 | 愛媛県松山市, 大手町
    - 大手町駅前ビル大手町3丁目6-20 | 静岡県沼津市
    # 中野駅 -> none
    ? 中野駅
    = 針中野駅 | 大阪府大阪市東住吉区, 駒川 | PublicTransport | 34.6171 | 135.5330
    = 中之島駅 | 大阪府大阪市北区, 中之島 | PublicTransport | 34.6906 | 135.4865
    # 高田駅 -> none
    ? 高田駅
    = 高田駅 | 奈良県大和高田市, 高砂町 | PublicTransport | 34.5163 | 135.7447
    ! 高田駅
    - 高田駅 | 奈良県大和高田市, 高砂町
    - 高田駅 | 新潟県上越市, 仲町
    - 高田駅 | 神奈川県横浜市港北区, 高田東
    - 高田駅 | 香川県高松市, 亀田町
    # 吉田病院 -> none
    ? 吉田病院
    = 吉田病院 | 〒631-0818, 奈良県奈良市, 西大寺赤田町1丁目7-1 | Hospital | 34.6994 | 135.7720
    = 吉田病院 | 〒573-0064, 大阪府枚方市, 北中振3丁目8-14 | Hospital | 34.8011 | 135.6314
    # 佐藤病院 -> none
    ? 佐藤病院
    = 佐藤病院 | 〒573-1124, 大阪府枚方市, 養父東町65-1 | Hospital | 34.8443 | 135.6803
    ! 佐藤病院
    - 佐藤病院 | 〒573-1124, 大阪府枚方市, 養父東町65-1
    - 佐藤病院 | 〒370-0836, 群馬県高崎市, 若松町96
    - 佐藤病院 | 〒483-8259, 愛知県江南市, 上奈良町緑48
    # 山口歯科 -> none
    ? 山口歯科
    = 山口歯科 | 〒530-0041, 大阪府大阪市北区, 天神橋3丁目8-19 天三北木村ビル | - | 34.7024 | 135.5114
    = 山口歯科医院 | 〒550-0001, 大阪府大阪市西区, 土佐堀1丁目5-17 | - | 34.6888 | 135.4917
    # 県立美術館 -> none
    ? 県立美術館
    = 兵庫県立美術館 | 〒651-0073, 兵庫県神戸市中央区, 脇浜海岸通1丁目1-1, HAT神戸内 | Museum | 34.6991 | 135.2182
    # 文化センター -> none
    ? 文化センター
    = Sushi Making Experience Namba | 〒542-0086, 大阪府大阪市中央区, 西心斎橋2丁目6-11 | School | 34.6692 | 135.4989
    = 占いの城ぴかれすく | 〒542-0085, 大阪府大阪市中央区, 心斎橋筋2丁目3-24, ジャパンライフ | - | 34.6700 | 135.5016
    = 総合学園ヒューマンアカデミー大阪校 | 〒542-0081, 大阪府大阪市中央区, 南船場4丁目3-2, ヒューリック心斎橋ビル | - | 34.6766 | 135.4999
    = 中之島センター | 〒530-0005, 大阪府大阪市北区, 中之島4丁目3-53 | - | 34.6928 | 135.4903
    # 松屋 銀座 -> none
    ? 松屋 銀座
    = MATSUYA GINZA | 〒104-8130, 東京都中央区, 銀座3丁目6-1 | Store | 35.6726 | 139.7667
    # 朝日 -> none
    ? 朝日
    = 朝日 | 大阪府大阪市此花区, 朝日 | - | 34.6857 | 135.4615
    + 朝日
    - 朝日 | 大阪府大阪市此花区
    - 朝日町 | 大阪府吹田市
    - 朝日心斎橋ビル西心斎橋1丁目10-41 | 大阪府大阪市中央区
    - 朝日ビル難波中1丁目2-4 | 大阪府大阪市浪速区
    - 朝日プラザ西道頓堀南堀江2丁目4-7 | 大阪府大阪市西区
    - 朝日生命難波ビル難波中3丁目5-13 | 大阪府大阪市浪速区
    - 朝日プラザ心斎橋東ビル東心斎橋1丁目6-27 | 大阪府大阪市中央区
    - 朝日プラザ心斎橋北南船場4丁目9-12 | 大阪府大阪市中央区
    - 朝日プラザ九条九条1丁目17-4 | 大阪府大阪市西区
    - 朝日ビル元町2丁目5-7 | 大阪府大阪市浪速区
    - 朝日生命辰野ビル安土町1丁目6-14 | 大阪府大阪市中央区
    - 朝日プラザ南堀江南堀江4丁目29-19 | 大阪府大阪市西区
    - 朝日プラザ天王寺パサージュ悲田院町4-39 | 大阪府大阪市天王寺区
    - 朝日が丘町 | 大阪府吹田市
    - 朝日プラザ江戸堀江戸堀3丁目6-25 | 大阪府大阪市西区
    # 駅前 -> none
    ? 駅前
    = 駅前 | 大阪府茨木市, 駅前 | - | 34.8168 | 135.5665
    + 駅前
    - 駅前 | 大阪府茨木市
    - アパホテルなんば北心斎橋駅前西心斎橋1丁目15-12 | 大阪府大阪市中央区
    - 相鉄フレッサイン大阪なんば駅前難波中1丁目6-5 | 大阪府大阪市浪速区
    - エスリード難波駅前元町1丁目2-5 | 大阪府大阪市浪速区
    - 若杉大阪駅前ビル曾根崎新地2丁目3-13 | 大阪府大阪市北区
    - 京橋駅前ビル片町2丁目4-5 | 大阪府大阪市都島区
    - M’PLAZA難波駅前幸町1丁目3-11 | 大阪府大阪市浪速区
    - 玉造駅前センタービル玉造元町2-16 | 大阪府大阪市天王寺区
    - セレニテ桜川駅前プリエ幸町2丁目7-10 | 大阪府大阪市浪速区
    - 生和玉造駅前ビル玉造1丁目5-8 | 大阪府大阪市中央区
    - 第一住建長堀橋駅前ビル南船場2丁目3-6 | 大阪府大阪市中央区
    - 奥内阿波座駅前マンション靱本町3丁目10-21 | 大阪府大阪市西区
    - メルヴェイユJR野田駅前野田3丁目13-35 | 大阪府大阪市福島区
    - 東横INN大阪JR野田駅前吉野2丁目2-2 | 大阪府大阪市福島区
    - グランスイート阿倍野駅前ローレルコート阿倍野筋2丁目4-43 | 大阪府大阪市阿倍野区
    # 本部 -> none
    ? 本部
    = 本部町 | 沖縄県国頭郡本部町 | - | 26.6575 | 127.8979
    # 東区東町1-1-1 -> none
    ? 東区東町1-1-1
    = 東町1丁目1-1 | 〒862-0901, 熊本県熊本市東区, 東町1丁目1-1 | - | 32.7909 | 130.7629
    + 東区東町1-1-1
    - 東町1-1-1 | 熊本県熊本市東区
    - 東町1-1-11 | 熊本県熊本市東区
    - 東町1-1-1 | 兵庫県神戸市須磨区
    - 井吹台東町1-1-1 | 兵庫県神戸市西区
    - 井吹台東町1-1-133 | 兵庫県神戸市西区
    - 東町1-1-13 | 兵庫県神戸市須磨区
    - 東町1-1-15 | 兵庫県神戸市須磨区
    - 東町1-1-17 | 兵庫県神戸市須磨区
    - 東町1-1-14 | 兵庫県神戸市須磨区
    - 東町1-1-16 | 兵庫県神戸市須磨区
    - 東町1-1-18 | 兵庫県神戸市須磨区
    - 東町1-1-12 | 兵庫県神戸市須磨区
    - 東町1-1-19 | 兵庫県神戸市須磨区
    - 東町1-1-10 | 兵庫県神戸市須磨区
    - 東町1-1-11 | 兵庫県神戸市須磨区
    # Charité Berlin -> none // an English device; two of its three hospitals
    ? Charité Berlin
    = Charité – Universitätsmedizin Berlin | Charitéplatz 1, 10117 Berlin, Germany | Hospital | 52.5250 | 13.3779
    = Charité - Universitätsmedizin Berlin | Augustenburger Platz 1, Wedding, 13353 Berlin, Germany | Hospital | 52.5423 | 13.3478
    = Charité | Augustenburger Platz 1, Wedding, 13353 Berlin, Germany | - | 52.5423 | 13.3478
    # 350 Fifth Avenue, New York, NY 10118 -> map // an English device
    ? 350 Fifth Avenue, New York, NY 10118
    = 350 5th Ave | 350 5th Ave, New York, NY  10118, United States | - | 40.7482 | -73.9851
    # 東京都新宿区西新宿2-8-1 -> map // an English device
    ? 東京都新宿区西新宿2-8-1
    = 8-1, Nishishinjuku 2-Chōme | 8-1, Nishishinjuku 2-Chōme, Shinjuku, Tokyo, Japan 160-0023 | - | 35.6895 | 139.6917
    # 221 Baker Street, London -> map // an English device
    ? 221 Baker Street, London
    = 221 Baker Street | 221 Baker Street, London, NW1 6XE, England | - | 51.5235 | -0.1584
    + 221 Baker Street, London
    - 221 Baker Street | London NW1, England
    - 221 Baker Street | Enfield, England
    # 24 Sussex Drive, Ottawa -> map // an English device
    ? 24 Sussex Drive, Ottawa
    = 24 Sussex Dr | 24 Sussex Dr, Ottawa ON K1M 1M4, Canada | - | 45.4444 | -75.6941
    + 24 Sussex Drive, Ottawa
    - 24 Sussex Dr | Ottawa, ON, Canada
    # 10 King Street, London -> none // an English device
    ? 10 King Street, London
    = 10 King Street | 10 King Street, London, WC2E 8HN, England | - | 51.5115 | -0.1244
    + 10 King Street, London
    - 10 King Street | London WC2E, England
    - 10 King Street | London W6, England
    - 10 King Street | London SW1Y, England
    - 10 King Street | Southall, England
    - 10 King Street | Richmond, England
    - 10 King Street | Twickenham, England
    - 10 King Street | East London, Eastern Cape, South Africa
    # 25 High Street, Newport -> none // an English device
    ? 25 High Street, Newport
    = 25 High Water | 25 High Water, Newport Coast, CA 92657, United States | - | 33.5798 | -117.8282
    # 100 Main St, Springfield -> none // an English device
    ? 100 Main St, Springfield
    = 100 Main St | 100 Main St, Springfield, MA 01108, United States | - | 42.0882 | -72.5789
    + 100 Main St, Springfield
    # 10 Church Street, Cambridge -> none // an English device
    ? 10 Church Street, Cambridge
    = 10 Church St | 10 Church St, Cambridge, MA 02138, United States | - | 42.3742 | -71.1197
    + 10 Church Street, Cambridge
    - 10 Church St | Cambridge, MA, United States
    - 10 Church Street | Willingham, Cambridge CB24 5HT, England
    - 10 Church Street | Ambleside, England
    - 10 Church Street | Great Shelford, Cambridge CB22 5EL, England
    # 123 Main Street, Portland -> none // an English device
    ? 123 Main Street, Portland
    = 123 SE Main St | 123 SE Main St, Portland, OR 97214, United States | - | 45.5139 | -122.6645
    # 12 Station Road, Richmond -> none // an English device
    ? 12 Station Road, Richmond
    = 12 Oroine House, Station Road | 12 Oroine House, Station Road, Kingston Upon Thames, KT1 4HG, England | - | 51.4146 | -0.3106
    # 50 Church Road, London -> none // an English device
    ? 50 Church Road, London
    = 50 Church Road | 50 Church Road, London, SW19 5AN, England | - | 51.4271 | -0.2149
    + 50 Church Road, London
    - 50 Church Road | London NW10, England
    - 50 Church Road | London SW19, England
    - 50 Church Road | London W7, England
    - 50 Church Road | London SW13, England
    - 50 Church Road | Mitcham, England
    - 50 Church Road | South Yardley, Yardley, Birmingham B25 8XE, England
    - 50 Church Road | Hayes, England
    # 15 Victoria Road, London -> none // an English device
    ? 15 Victoria Road, London
    = 15 Victoria Road | 15 Victoria Road, London, N22 7XA, England | - | 51.5993 | -0.1254
    + 15 Victoria Road, London
    - 15 Victoria Valley Rd | London Lakes, TAS, Australia
    # 8 Albert Road, Manchester -> none // an English device
    ? 8 Albert Road, Manchester
    = 8 Albert Road | 8 Albert Road, Levenshulme, Manchester, M19 3PJ, England | - | 53.4443 | -2.1923
    + 8 Albert Road, Manchester
    - 8 Albert Road | Levenshulme, Manchester M19 3PJ, England
    - 8 Albert Road | Bolton, England
    - 8 Albert Road | Whitefield, Manchester M45 8NN, England
    - 8 Albert Road | Cheadle Hulme, Cheadle SK8 5DA, England
    - 8 Albert Road | Hale, Altrincham WA15 9AN, England
    - 8 Albert Road | Heaton Mersey, Stockport SK4 4EQ, England
    - 8 Albert Road | Farnworth, Bolton, England
    # 5 Park Road, London -> none // an English device
    ? 5 Park Road, London
    = 5 Kelland Close, Park Road | 5 Kelland Close, Park Road, London, N8 8JS, England | - | 51.5836 | -0.1279
    # 3 Market Street, Newport -> none // an English device
    ? 3 Market Street, Newport
    = 3 Market Street | 3 Market Street, Newport, NP20 1FU, Wales | - | 51.5891 | -2.9968
    + 3 Market Street, Newport
    - 3 Market St | Newport, VIC, Australia
    # 20 Queen Street, Oxford -> none // an English device
    ? 20 Queen Street, Oxford
    = 20 Queen Street | 20 Queen Street, Oxford, OX1 1EP, England | - | 51.7513 | -1.2594
    + 20 Queen Street, Oxford
    - 20 Queen St | Oxford, New Zealand
    # 7 Green Lane, Birmingham -> none // an English device
    ? 7 Green Lane, Birmingham
    = 7 Green Lane | 7 Green Lane, Small Heath, Birmingham, B9 5BU, England | - | 52.4727 | -1.8653
    + 7 Green Lane, Birmingham
    - 7 Green Lane | Small Heath, Birmingham B9 5BU, England
    - 7 Green Lane | Castle Bromwich, Birmingham B36 0AY, England
    - 7 Green Lane | Soho, Handsworth, Birmingham B21 0DE, England
    - 7 Green Lane | Great Barr, Birmingham B43 5JX, England
    - 7 Green Lane | Soho, Birmingham, England
    - 7 Green Lane | Coleshill, Birmingham, England
    - 7 Green Lane | Quinton, Birmingham B32 1EP, England
    # 40 Mill Lane, Cambridge -> none // an English device
    ? 40 Mill Lane, Cambridge
    = 40 Mill Lane | 40 Mill Lane, Cambridge, CB2, England | - | 52.2018 | 0.1168
    + 40 Mill Lane, Cambridge
    - 40 Mill Lane | Cambridge, England
    - 40 Mill Lane | Sawston, Cambridge CB22 3HZ, England
    - 40 Mill Lane | Impington, Cambridge CB24 9XN, England
    - 40 Mill Lane | Linton, Cambridge CB21 4JY, England
    - 40 Mill Lane | Burwell, Cambridge CB25 0HJ, England
    - 40 Mill Lane | Whittlesford, Cambridge CB22 4NE, England
    # 60 Grand Avenue, New York -> none // an English device
    ? 60 Grand Avenue, New York
    = 60 Grand Ave | 60 Grand Ave, Brooklyn, NY 11205, United States | - | 40.6954 | -73.9645
    # 18 High Street, Oxford OX1 4AF -> none // an English device
    ? 18 High Street, Oxford OX1 4AF
    = 18 The Mitre, High Street | 18 The Mitre, High Street, Oxford, OX1 4AQ, England | - | 51.7524 | -1.2561
    # 1 Main St, Springfield, IL 62701 -> none // an English device
    ? 1 Main St, Springfield, IL 62701
    = Main St | Main St, Springfield, IL 62702, United States | - | 39.8325 | -89.6393
    # London, England -> none // an English device
    ? London, England
    = London | London, England | - | 51.5034 | -0.0795
    + London, England
    - London | England
    - City of London | London, England
    - Enfield | London, England
    - Wandsworth | London, England
    - Lambeth | London, England
    - Londonderry, NH | United States
    - Harrow | London, England
    - Ealing | London, England
    - Bromley | London, England
    - Croydon | London, England
    - Hackney | London, England
    - Newham | London, England
    - Greenwich | London, England
    - Islington | London, England
    - Lewisham | London, England
    # Cambridge, MA -> map // an English device
    ? Cambridge, MA
    = Cambridge | Cambridge, MA, United States | - | 42.3668 | -71.1061
    # Orange County, CA -> none // an English device
    ? Orange County, CA
    = Orange County | Orange County, CA, United States | - | 33.6757 | -117.7772 | wide
    # Maui, HI -> none // an English device
    ? Maui, HI
    = Maui | Maui, HI, United States | - | 20.8028 | -156.3019 | wide
    # Tuscany, Italy -> none // an English device
    ? Tuscany, Italy
    = Tuscany | Tuscany, Italy | - | 43.7770 | 11.2582 | wide
    # Paris, France -> none // an English device
    ? Paris, France
    = Paris | Paris, France | - | 48.8568 | 2.3511
    + Paris, France
    - Paris | France
    - Paris | 47330 Castillonnès, France
    - Paris | 47350 Labretonie, France
    - Paris | 32160 Couloumé-Mondebat, France
    - Paris | 72540 Chemiré-en-Charnie, France
    - Paris | 40700 Cazalis, France
    # Newport, Wales -> none // an English device
    ? Newport, Wales
    = Newport | Newport, Pembrokeshire, Wales | - | 52.0163 | -4.8327
    + Newport, Wales
    - Newport | Wales
    - Newport | Pembrokeshire, Wales
    - Newport | Newport, Wales
    # Paris -> none // an English device
    ? Paris
    = Paris | Paris, France | - | 48.8568 | 2.3511
    # Springfield -> none // an English device
    ? Springfield
    = Springfield | Springfield, MO, United States | - | 37.2071 | -93.2924
    # Newport -> none // an English device
    ? Newport
    = Newport Beach | Newport Beach, CA, United States | - | 33.6099 | -117.8726
    # Frankfurt -> none // an English device
    ? Frankfurt
    = Frankfurt | Frankfurt, Hesse, Germany | - | 50.1106 | 8.6802
    # Georgia -> none // an English device
    ? Georgia
    = Georgia | Georgia | - | 42.0502 | 43.3243
    # Palace Theatre, Manchester -> map // an English device
    ? Palace Theatre, Manchester
    = Palace Theatre Manchester | 97 Oxford St, City Centre, Manchester, M1 6FT, England | Theater | 53.4750 | -2.2410
    ! Palace Theatre, Manchester
    - Palace Theatre Manchester
    - Q-park Palace Theatre Manchester | 97 Oxford Street, City Centre, Manchester, M1 6ET, England
    - 1 Palace Theatre, Oxford Street | City Centre, Manchester M1 6FT, England
    # Palace Theatre -> none // an English device
    ? Palace Theatre
    = Palace Theatre | 160 W 47th St, New York, NY 10036, United States | Theater | 40.7589 | -73.9841
    = The Palace | 61 Atlantic St, Stamford, CT 06901, United States | MusicVenue | 41.0544 | -73.5394
    = Palace Theater | 100 E Main St, Waterbury, CT 06702, United States | Theater | 41.5549 | -73.0394
    = Palace Theatre | 1564 Broadway, New York, NY 10036, United States | Theater | 40.7589 | -73.9842
    ! Palace Theatre
    - Palace Theatre | 160 W 47th St, New York, NY 10036, United States
    - Palace Theatre | Shaftesbury Ave, London, W1D 5AY, England
    - Palace Theatre | 34 W Broad St, Columbus, OH 43215, United States
    - Palace Theatre | 19 Clinton Ave, Albany, NY 12207, United States
    - Palace Theatre | 801 CM Fagan Dr, Hammond, LA 70403, United States
    # Trinity College -> none // an English device
    ? Trinity College
    = Trinity College Dublin | College Green, Dublin 2, D02 PN40, Ireland | University | 53.3438 | -6.2553
    # Victoria Station -> none // an English device
    ? Victoria Station
    = London Victoria Station | London, England | PublicTransport | 51.4945 | -0.1449
    = Victoria Station | London, England | PublicTransport | 51.4964 | -0.1439
    ! Victoria Station
    - Victoria Station | London, England
    - Victoria Station | London, England
    - Victoria Station | Pewaukee, WI, United States
    - Victoria Station | Manchester, England
    - Victoria Station | Woodstock, GA, United States
    - Victoria Station | Davison, MI, United States
    - Victoria Station | De Soto, MO, United States
    # Olympiastadion -> none // an English device
    ? Olympiastadion
    = Olympic Stadium | 80809 Munich, Bavaria, Germany | Stadium | 48.1731 | 11.5466
    # Memorial Coliseum -> none // an English device
    ? Memorial Coliseum
    = Veterans Memorial Coliseum | 1 Center Court, Portland, OR 97227, United States | Stadium | 45.5323 | -122.6692
    # Nationaltheater -> none // an English device
    ? Nationaltheater
    = Nationaltheater | Munich, Bavaria, Germany | PublicTransport | 48.1393 | 11.5789
    ! Nationaltheater
    - Nationaltheater | Mozartstraße 9, 68161 Mannheim, Deutschland
    - National Theater of Korea | 장춘단로 59, 서울특별시 중구, 대한민국
    - Nationaltheater | München, Bayern, Deutschland
    # 25 High Street, Newport, Wales -> none // an English device
    ? 25 High Street, Newport, Wales
    = 25 High Street | 25 High Street, Abercarn, Newport, NP11 5GQ, Wales | - | 51.6488 | -3.1354
    + 25 High Street, Newport, Wales
    - 25 High Street | Newport, Wales
    - 25 High Street | Caerleon, Newport NP18 1AG, Wales
    - 25 High Street | Newbridge, Newport NP11 4FH, Wales
    - 25 High Street | Pentwynmawr, Newbridge, Newport NP11 4HG, Wales
    - 25 High Street | Abercarn, Newport NP11 5GQ, Wales
    - 25 High Street | Cross Keys, Newport NP11 7FR, Wales
    - 25 High Street | Ynysddu, Newport NP11 7JJ, Wales
    # 1 George Street, Sydney NSW 2000 -> none // an English device
    ? 1 George Street, Sydney NSW 2000
    = 1 George St | 1 George St, Leichhardt NSW 2040, Australia | - | -33.8879 | 151.1489
    # Bahnhofstrasse 1, 8001 Zürich -> map // an English device
    ? Bahnhofstrasse 1, 8001 Zürich
    = Bahnhofstrasse 1 | Bahnhofstrasse 1, 8001 Zürich, Switzerland | - | 47.3673 | 8.5399
    # 12 Rue de Rivoli, Paris -> none // an English device
    ? 12 Rue de Rivoli, Paris
    = 12 Rue de Rivoli | 12 Rue de Rivoli, 75004 Paris, France | - | 48.8557 | 2.3600
    + 12 Rue de Rivoli, Paris
    - Rue de Rivoli, Paris | France
    """
}

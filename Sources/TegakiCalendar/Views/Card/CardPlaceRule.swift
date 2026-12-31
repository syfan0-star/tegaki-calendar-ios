import Foundation

// The version after 1.8 (docs/R1_9_CONTRACT.md 0s-21): which answer of the map service a card believes when an event's place is only
// typed text. A search nearly always finds something (「会議室 3」 is a hall in Osaka to it), and a wrong map is worse than none. So:
//
// 1. A map is shown only when the answer carries what was typed whole, as words and not as parts of longer ones: an address with its
//    street, its number and its town, or the own name of the place or the town.
// 2. And only when no other town answers to the same words: the text names a town that is the only one of its name (with its prefecture,
//    state or postcode, or a Japanese city), or the service's own list has the place once and no other. What two questions cannot tell has
//    no map.
//
// Pure functions over what was typed and what came back: no network, no MapKit (`CardGeocoder` asks, `CardPlaceRuleTests` has recorded
// answers).

/// One thing the map service found for a text.
struct CardPlaceFind: Equatable {
    var name: String
    /// Its whole address on one line, as the service writes it.
    var address: String
    /// The raw value of its `MKPointOfInterestCategory`.
    var category: String?
    var coordinate: CardCoordinate
    /// A prefecture, a state, a county, a country, a large island, a sea: no town, and nobody goes to its middle (`CardPlaceService.isWide`).
    var isWide = false
}

/// One line of the map service's list of names (`MKLocalSearchCompletion`): a place's name and where it is.
struct CardPlaceName: Equatable {
    var title: String
    var place: String
}

/// The questions a card has for the map service (two at most for one place).
struct CardPlaceService {
    /// What it finds for a text.
    var search: @MainActor (String) async throws -> [CardPlaceFind]
    /// The places in its list whose names are like the text.
    var names: @MainActor (String) async throws -> [CardPlaceName]
    /// The addresses, quarters and towns in its list that are like the text.
    var addresses: @MainActor (String) async throws -> [CardPlaceName]
}

enum CardPlaceRule {
    enum Verdict: Equatable {
        /// The address or the name in a town that is the only one of its name: nothing more to ask.
        case place(CardCoordinate)
        /// The address that was typed: right unless another town the text can mean has the same one (`isOnlyAddress`).
        case address(CardPlaceFind)
        /// The town or the quarter that was typed: right unless there is another of its name (`isOnlyArea`).
        case area(CardPlaceFind)
        /// The name that was typed: right unless another town has the same one (`isAlone`).
        case named(CardPlaceFind, words: String)
        case nothing
    }

    /// Longer texts are notes, not places; the service refuses them.
    static let longest = 200
    /// The service's list has never more lines than this: a list so long may have left one out.
    static let fullList = 15
    /// Finds of one name this close together are one place (m): a station of two companies, a hospital and its entrance.
    static let near = 1_000.0

    /// Where the typed place is, or nil when no answer can be believed. Of a longer text with an address in it only the address is asked,
    /// and the whole text when that finds nothing. Never more than two questions, and never more than the typed words.
    @MainActor
    static func place(_ question: String, _ service: CardPlaceService) async throws -> CardCoordinate? {
        let part = addressPart(question), asked = part ?? question
        switch verdict(asked, try await service.search(asked)) {
        case .place(let place):
            return place
        case .address(let find):
            // 「〒430-0929 中央区中央3-2-1」: the postcode is not asked, but it tells the town.
            if hasPostcode(find, question) { return find.coordinate }
            return isOnlyAddress(find, typed: asked, among: try await service.addresses(evenNumbers(asked))) ? find.coordinate : nil
        case .named(let find, let words) where part == nil:
            return isAlone(find, among: try await service.names(words)) ? find.coordinate : nil
        case .area(let find) where part == nil:
            return isOnlyArea(find, typed: asked, among: try await service.addresses(asked)) ? find.coordinate : nil
        default:
            guard part != nil, case .place(let place) = verdict(question, try await service.search(question)) else { return nil }
            return place
        }
    }

    /// 4ー2ー8 and 4−2−8 as 4-2-8: the list knows only that.
    private static func evenNumbers(_ text: String) -> String {
        text.replacingOccurrences(of: "(?<=[0-9０-９])[‐-―−－ー~〜](?=[0-9０-９])", with: "-", options: .regularExpression)
    }

    // MARK: What is asked

    /// Links (with `://`, of a known scheme, a host with a path or a common ending) and mail addresses: cut out, the rest is asked.
    private static let links = [
        #"[a-z][a-z0-9+.-]*://\S*"#, #"(?<![a-z])(?:mailto|sms|sips?|skype|msteams|zoommtg|facetime(?:-audio)?|callto|webex|whatsapp|line):\S*"#, #"\S+@\S+"#,
        #"(?:[a-z0-9-]+\.)+[a-z]{2,}[/?#:]\S*"#,
        #"(?:[a-z0-9-]+\.)+(?:com|net|org|io|us|jp|co|me|tv|app|dev|edu|gov|info|biz|de|fr|uk|eu|kr|cn|tw|live|link|page|site)(?!\.?[a-z0-9])"#
    ].joined(separator: "|")

    /// The numbers of an address, in the forms that addresses have, and floors. In the east the number stands behind its town; with a space
    /// between only when it has two parts (「港区 山田 1234」 is a telephone), and never behind 号 or 番号. It has up to three digits, for four are
    /// mostly a passcode behind somebody's name (「渋谷区佐藤4821」); four only behind a quarter or a street (「旭区今宿東町1555」; 中村 is a name of
    /// people), or when the prefecture stands before it all. A postcode has a prefecture behind it.
    private static let numbersOfPlaces = [
        #"\p{Han}[都道府県市區区町村郡][\p{Han}\p{Hiragana}\p{Katakana}ー]{0,20}(?<![号號码碼话話机機线線])(?!0)\d{1,3}(?!\d)(?:(?:丁目|番地の?|番|号|[のノ‐-―−ー~〜-])\d{1,3}(?!\d))*"#,
        #"(?:\p{Han}[都道府県市區区郡][\p{Han}\p{Hiragana}\p{Katakana}ー]{0,20}[町字路街道]|(?:東京都|北海道|京都府|大阪府|\p{Han}{2,3}県)[\p{Han}\p{Hiragana}\p{Katakana}ー]{1,12}[市区町村郡][\p{Han}\p{Hiragana}\p{Katakana}ー]{0,20})(?!0)\d{4}(?!\d)(?:(?:番地の?|番|号|[のノ‐-―−ー~〜-])\d{1,3}(?!\d))*"#,
        #"\p{Han}[都道府県市區区町村郡][\p{Han}\p{Hiragana}\p{Katakana}ー\s]{0,20}(?!0)\d{1,3}(?!\d)(?:(?:丁目|番地の?|番|号|[のノ‐-―−ー~〜-])\d{1,3}(?!\d))+"#,
        #"〒\s*\d{3}-?\d{4}(?!\d)|(?<!\d)\d{3}-\d{4}(?=[\s、,]*(?:日本[\s、,]*)?\p{Han}{2,3}[都道府県])|(?<!\d)\d{5}(?=\s+(?:대한민국\s+)?[가-힣]+[시도]\s)"#,
        #"[가-힣][시군구]\s+(?:[가-힣]+\s+){0,2}[가-힣]+\d{0,3}[로길동리가]\s{0,2}\d{1,4}(?:-\d{1,3})?(?![\d-])"#,
        floor + "(?![a-z0-9])"
    ].joined(separator: "|")
    private static let floor = #"(?:b|地下)?\d{1,2}(?:f|階|阶|楼|層|层|층)"#
    /// In the west a number of up to five digits begins a piece between commas and goes on in letters ("1600 Pennsylvania Avenue NW, …",
    /// "…, 10117 Berlin"), or it stands behind a state at the end of one ("…, NY 10118").
    private static let street = #"^\s*(?:\d{1,5}|\d{4}-\d{3})(?=[a-z]?\s+(?:\p{Latin}|\d+(?:st|nd|rd|th)\s))"#, stateCode = #"(?-i:\b[A-Z]{2}\s+\d{5}(?:-\d{4})?|\b(?:NSW|VIC|QLD|WA|SA|TAS|ACT|NT)\s+\d{4})\s*$"#
    /// Four digits or more there are a postcode only with a town behind them, which has a large letter, and the number of a house in another
    /// piece ("Unter den Linden 77, 10117 Berlin"); "Lobby, 4821 then star" is a passcode.
    private static let large = #"^\s*\d{4,5}(?!\d)"#, town = #"^\s*\d{4,5}(?:-\d{3})?\s+(?-i:\p{Lu})"#
    private static let house = #"\p{L}[^\d]*\s\d{1,4}[a-z]?\s*$|^\s*\d{1,4}[a-z]?(?:\s+(?:bis|ter))?\s+\p{L}"#

    /// Other numbers are no place and nobody's business (a telephone, a meeting, a passcode): four digits or more with no letter between them,
    /// and letters and digits in one word (x7Kq9) or in groups (K7QF-9XTM).
    private static let numbers = [
        #"\d(?:[^\p{L}\d\n,_|]{0,4}\d){3}"#,
        #"(?<![a-z0-9])(?!\d+(?:st|nd|rd|th|bis|ter|[a-z])(?![a-z0-9]))(?=[a-z]*\d)(?=\d*[a-z])[a-z0-9]{5,}"#,
        #"(?<![a-z0-9-])(?=[a-z0-9-]*(?:[a-z]\d|\d[a-z]))(?:[a-z0-9]{2,6}-)+[a-z0-9]{2,6}(?![a-z0-9-])"#
    ].joined(separator: "|")
    /// A dot between letters (a link that was not cut), and for what is shorter or has no digit the words that say what follows.
    private static let words = [
        #"\p{L}[\p{L}\d-]*\.\p{Latin}{2}"#, #"(?<![a-z])[a-z]{3}-[a-z]{4}-[a-z]{3}(?![a-z])"#,
        #"(?:(?<!\p{L})(?:tel|phone|fax|ext|id|pin|code|codice|código|clave)(?!\p{L})|電話|携帯|内線|☎|☏|📞)\D{0,3}\d"#,
        #"(?<!\p{L})(?:passcode|password|pwd|pw|mdp|kennwort|passwort|mot de passe|code d.acc[eè]s|contraseña|senha)(?!\p{L})|パスコード|パスワード|暗証|密码|密碼|口令|비밀번호|비번|암호|合言葉|暗号"#
    ].joined(separator: "|")

    private static func cut(_ text: String, _ pattern: String, _ by: String = " ") -> String {
        text.replacingOccurrences(of: pattern, with: by, options: [.regularExpression, .caseInsensitive])
    }

    private static func has(_ text: String, _ pattern: String) -> Bool { text.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil }

    /// Whether something in the text (in one width) is no place and must not be sent.
    private static func isPrivate(_ text: String) -> Bool {
        guard !has(text, words) else { return true }
        let left = cut(text, numbersOfPlaces, "|")
        // 「SHIBUYA109」 alone is a name.
        guard !has(left, #"^\s*[a-z]+\d{1,3}[\s|]*$"#) else { return false }
        // (812,345,678 is one number.)
        var pieces = cut(left, #"(?<=\d),(?=\d{3}(?!\d))"#).components(separatedBy: CharacterSet(charactersIn: ",;()\n"))
        let isStreet = pieces.contains { has($0, street) }, isWhole = isStreet && pieces.contains { has($0, stateCode) }
        if isWhole { pieces = pieces.map { cut($0, stateCode, "|") } }
        if isWhole || pieces.count > 1 {
            let houses = pieces.indices.filter { has(pieces[$0], house) }
            pieces = pieces.enumerated().map { i, piece in
                isWhole || !has(piece, large) || has(piece, town) && houses.contains { $0 != i } ? cut(piece, street, "|") : piece
            }
        }
        return pieces.contains { has($0, numbers) }
    }

    /// What of the typed text is asked: no link and no mail address, and of a text with a telephone number, a passcode or something like them
    /// (`isPrivate`) only the Japanese address in it (what else is there is mostly somebody's name). Nil when nothing is left that could be a
    /// place (one letter, a whole page of notes).
    static func question(_ text: String) -> String? {
        // One width for all letters (ｈｔｔｐｓ：／／, ０３−１２３４−５６７８).
        let even = text.precomposedStringWithCompatibilityMapping, open = cut(even, links)
        var words = open == even ? text : open
        if isPrivate(open) {
            guard let address = townWithNumber(open), !isPrivate(address) else { return nil }
            words = address
        }
        let question = words.trimmingCharacters(in: .whitespacesAndNewlines)
        guard question.count <= longest, fold(question).filter(\.isLetter).count >= 2 else { return nil }
        return question
    }

    /// The address inside a longer text (the lines under a name, the part in brackets), which is asked alone; nil when there is none.
    static func addressPart(_ question: String) -> String? {
        let lines = question.split(whereSeparator: \.isNewline).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        let below = lines.dropFirst().joined(separator: "\n")
        // (「Hauptstr. 5 ⏎ 80331 München」 is one address, its second line none.)
        let numbers = Token.all(below).filter(\.isNumber)
        if !numbers.isEmpty, numbers.map(\.isPostcode) != [true], fold(below).contains(where: \.isLetter) { return townWithNumber(below) ?? below }
        let address = townWithNumber(question)
        return address == question ? nil : address
    }

    // MARK: What is believed

    static func verdict(_ question: String, _ finds: [CardPlaceFind]) -> Verdict {
        func isOnePlace(_ finds: [CardPlaceFind], _ first: CardPlaceFind) -> Bool { finds.allSatisfy { distance($0.coordinate, first.coordinate) <= near } }
        let addresses = finds.filter { isAddress($0, typed: question) }
        if let first = addresses.first {
            guard isOnePlace(addresses, first) else { return .nothing }
            return town(of: first, in: question)?.isOnly == true ? .place(first.coordinate) : .address(first)
        }
        let typed = fold(question)
        func carries(_ find: CardPlaceFind) -> Bool {
            name(find.name) == typed || hasTown(find, typed) || rest(typed, without: name(find.name)).map(isFloor) == true
        }
        // Every find of the typed name counts, believed or not: two far apart are two places. Without one of that very name, longer
        // names with all the typed words count too ("Charité Berlin" is three hospitals).
        let named = finds.contains { name($0.name) == typed }, words = Set(Token.all(question).map(\.text))
        let same = finds.filter { find in
            name(find.name).count >= 2 && !isArea(find) && (carries(find) || !named && words.isSubset(of: Token.all(find.name).map(\.text)))
        }
        if same.isEmpty {
            let areas = finds.filter { area($0, typed: question) != nil }
            guard let first = areas.first, isOnePlace(areas, first) else { return .nothing }
            return area(first, typed: question)?.isOnly == true ? .place(first.coordinate) : .area(first)
        }
        guard let first = same.first(where: { carries($0) && (isKnown($0) || hasTown($0, typed)) }), isOnePlace(same, first) else { return .nothing }
        return hasOnlyTown(first, question) ? .place(first.coordinate)
            : .named(first, words: hasTown(first, typed) ? question : self.words(of: first, in: question))
    }

    /// The typed words that are the name of `find` (without the floor behind them).
    private static func words(of find: CardPlaceFind, in question: String) -> String {
        let own = name(find.name)
        return question.indices.lazy.map { String(question[...$0]) }.first { fold($0) == own } ?? question
    }

    /// A place's name as people type it: 「京セラドーム大阪(大阪ドーム)」 and 「大阪市役所 本庁舎」 without their ends.
    private static func name(_ name: String) -> String {
        fold(name.replacingOccurrences(of: #"\s*(?:[(（][^()（）]*[)）]|本庁舎)\s*$"#, with: "", options: .regularExpression))
    }

    /// Whether `find` is the one place of its name in the service's list: it is there, and no other town has one. A place the list does
    /// not name, or names without saying where it is, and one in a full list must tell its own town.
    ///
    /// Of a landmark the service has often one answer where many towns have one ("Old Town Hall" is Salzburg's to it, 「城隍庙」 Shanghai's):
    /// it needs no line of its own in a list that is not full, but there may be no other one. Only its own city in its name outweighs those
    /// (another 東京タワー stands in 三重県), if no other one could be called after its town.
    static func isAlone(_ find: CardPlaceFind, among names: [CardPlaceName]) -> Bool {
        let own = name(find.name), same = names.filter { name($0.title) == own }
        let others = same.filter { isSameTown($0.place, find.address, name: own) == false }
        if find.category == landmark {
            guard names.count < fullList else { return others.isEmpty && !same.isEmpty }
            return others.isEmpty || hasItsCity(find) && !others.contains { isTold(own, by: $0.place) }
        }
        guard names.count < fullList || tellsItsTown(find) else { return false }
        return others.isEmpty && (tellsItsTown(find) || same.contains { isSameTown($0.place, find.address, name: own) == true })
    }

    // MARK: The address

    /// The town of a typed text that the answer's address has too, whole.
    private struct Town {
        /// The typed words it stands in: 「中央区」 before the street, "Cambridge" and "MA" behind it.
        var typed: [String]
        /// No other town answers to them.
        var isOnly: Bool
    }

    /// `find` is an address (its name has a number, 「西新宿2丁目8-1」, "10 Downing Street") that stands whole in the typed text, street,
    /// number and town: 「丸の内1-9-1」 alone is in Tokyo and in Nagoya, "10 King Street, London" is not in East London.
    static func isAddress(_ find: CardPlaceFind, typed: String) -> Bool { town(of: find, in: typed) != nil }

    private static func town(of find: CardPlaceFind, in typed: String) -> Town? {
        let street = Token.all(find.name), text = Token.all(typed)
        guard find.category == nil, street.contains(where: \.isNumber) else { return nil }
        if street.contains(where: \.isEastern) { return easternTown(find.address, street, text) }
        return text.contains(where: \.isEastern) ? readTown(find, typed) : latinTown(find.address, street, typed)
    }

    /// Whether the service's list has the address of `find` and has it in no other town that the typed words can mean. A list without
    /// it, a full one, or one with a line it cannot tell says nothing.
    static func isOnlyAddress(_ find: CardPlaceFind, typed: String, among names: [CardPlaceName]) -> Bool {
        guard names.count < fullList, let town = town(of: find, in: typed) else { return false }
        let street = Token.all(find.name), isEastern = street.contains(where: \.isEastern), whole = letters(find.address, before: street)
        let own = parts(find.address, without: street), numbers = Set(Token.all(find.address).filter(\.isNumber).map(\.text))
        var isThere = false
        for line in names where Token.all(line.title).map(\.short) == street.map(\.short) {
            if isEastern {
                guard let whole, let place = letters(line.place, before: []), !place.isEmpty else { return false }
                guard ending(place, of: town.typed) != nil else { continue }
                guard whole.hasSuffix(place) else { return false }
            } else {
                let place = parts(line.place, without: street)
                guard let first = place.first, !first.text.contains(where: Token.isEastern) else { return false }
                guard town.typed.allSatisfy({ run($0, in: place) != nil }) else { continue }
                guard Set(place.map(\.text)).isSubset(of: own.map(\.text)), Token.all(line.place).filter(\.isNumber).allSatisfy({ numbers.contains($0.text) }) else { return false }
            }
            isThere = true
        }
        return isThere
    }

    /// 「東京都中央区, 銀座4丁目6-16」: the town stands before the street.
    private static func easternTown(_ address: String, _ street: [Token], _ text: [Token]) -> Town? {
        guard let at = Token.range(of: street, in: text), let region = letters(address, before: street) else { return nil }
        var before = (text[..<at.lowerBound].reversed().prefix { !$0.isNumber }.reversed() + [text[at.lowerBound].dropping(suffix: street[0])]).map(\.text).filter { !$0.isEmpty }
        // 「長野市大字鶴賀緑町1613」: the map service leaves 大字 out.
        if let last = before.last, let mark = last.range(of: "大?字$", options: .regularExpression) { before[before.count - 1] = String(last[..<mark.lowerBound]) }
        // 「京都市中京区寺町通御池上る上本能寺前町488」: in Kyoto the way there stands between the ward and the quarter.
        if region.hasPrefix("京都府京都市"), let way = before.joined().range(of: "(?<=区).+(?:[上下]が?|入り?)[るル]?$", options: .regularExpression) {
            before = [String(before.joined()[..<way.lowerBound])]
        }
        let others = text[..<at.lowerBound] + text[at.upperBound...]
        if codes(Array(others)).intersection(codes(Token.all(address))).contains(where: { $0.count >= 5 }) { return Town(typed: before, isOnly: true) }
        return ending(region, of: before).map { Town(typed: before, isOnly: $0.isOnly) }
    }

    /// "350 5th Ave, New York, NY 10118, United States": the town stands behind the street, between commas.
    private static func latinTown(_ address: String, _ street: [Token], _ typed: String) -> Town? {
        let text = pieces(typed).enumerated().flatMap { n, piece in piece.map { (piece: n, token: $0) } }, name = street.map(\.short)
        guard let at = text.indices.first(where: { text[$0...].prefix(name.count).map(\.token.short) == name }),
              street[0].isNumber || at == 0 || text[at - 1].piece != text[at].piece else { return nil } // not the end of a longer street
        let others = Array(text[..<at]) + text[(at + name.count)...], own = parts(address, without: street), whole = Token.all(address)
        let codes = codes(others.map(\.token)).intersection(codes(whole))
        // The town may be written in the phone's language ("10117 ベルリン"). Four digits are a town in Austria and another one in
        // Switzerland: there the town must stand in the answer too.
        if codes.contains(where: { $0.count >= 5 || $0.contains(where: \.isLetter) }) { return Town(typed: [], isOnly: true) }
        var words: [String] = [], found: Set<Int> = []
        for (n, piece) in Dictionary(grouping: others.indices, by: { others[$0].piece * 2 + ($0 < at ? 0 : 1) }).sorted(by: { $0.key < $1.key }) {
            let tokens = piece.map { others[$0].token }, word = tokens.filter { !$0.isNumber }.map(\.text).joined(), range = run(word, in: own)
            // Before the street stands what one likes ("Flat 2"); behind it everything is the address's.
            let isBehind = n % 2 == 1
            if isBehind, !tokens.filter(\.isNumber).allSatisfy(whole.contains) || !word.isEmpty && range == nil { return nil }
            if let range {
                words.append(word)
                found.formUnion(range)
            }
        }
        guard found.contains(where: { own[$0].kind == .town }) else { return nil }
        return Town(typed: words, isOnly: !codes.isEmpty || found.contains { own[$0].kind == .state })
    }

    /// The phone is in another language than the text (「東京都新宿区西新宿2-8-1」 is "8-1, Nishishinjuku 2-Chōme, Shinjuku, Tokyo"): the
    /// numbers are the same, all of them, the names read the same, and the town is the only one of its name.
    private static func readTown(_ find: CardPlaceFind, _ typed: String) -> Town? {
        guard let part = townWithNumber(typed) else { return nil }
        func numbers(_ text: String) -> [String] { Token.all(text).filter { $0.isNumber && !$0.isPostcode }.flatMap { $0.text.split(separator: "-").map(String.init) }.sorted() }
        guard numbers(part).count > 1, numbers(part) == numbers(find.name) else { return nil }
        let text = Array(part.prefix { !Token.isDigit($0) }), street = sound(Token.all(find.name).filter { !$0.isNumber && $0.text != "chome" }.map(\.text).joined())
        guard let at = text.indices.dropFirst().first(where: { "市区町村郡".contains(text[$0 - 1]) && sound(reading(String(text[$0...]))) == street }) else { return nil }
        let region = plain(String(text[..<at])), read = sound(reading(String(text[..<at])))
        let towns = parts(find.address, without: Token.all(find.name)).filter { $0.kind == .town && !sound($0.text).hasPrefix(street + "chome") }.map { sound($0.text) }
        guard let only = ending(region, of: [region]), only.isOnly, !towns.isEmpty,
              (hasPrefecture(region) || towns.count == 1 ? towns : towns.dropLast()).allSatisfy(read.contains) else { return nil }
        return Town(typed: [region], isOnly: true)
    }

    /// How Japanese is read, in Latin letters.
    private static func reading(_ text: String) -> String {
        let whole = CFRange(location: 0, length: text.utf16.count)
        guard let words = CFStringTokenizerCreate(nil, text as CFString, whole, kCFStringTokenizerUnitWordBoundary, Locale(identifier: "ja") as CFLocale) else { return "" }
        var reading = ""
        while CFStringTokenizerAdvanceToNextToken(words) != [] {
            reading += CFStringTokenizerCopyCurrentTokenAttribute(words, kCFStringTokenizerAttributeLatinTranscription) as? String ?? "?"
        }
        return reading
    }

    /// Shibakōen, Shibakouen and Shibakoen, Namba and Nanba are one.
    private static func sound(_ latin: String) -> String {
        var sound = plain(latin).filter(\.isLetter)
        for (one, other) in [("ou", "o"), ("oo", "o"), ("uu", "u"), ("mb", "nb"), ("mm", "nm"), ("mp", "np")] { sound = sound.replacingOccurrences(of: one, with: other) }
        return sound
    }

    /// The postcodes among the words of an address: five digits, or 〒100-0005, or SW1A 2AA.
    private static func codes(_ tokens: [Token]) -> Set<String> {
        let british = zip(tokens, tokens.dropFirst()).filter { one, other in
            one.text.range(of: "^[a-z]{1,2}[0-9][0-9a-z]?$", options: .regularExpression) != nil && other.text.range(of: "^[0-9][a-z](?:[a-z]|[0-9])$", options: .regularExpression) != nil
        }
        return Set(tokens.filter(\.isPostcode).map(\.digits) + british.map { $0.text + $1.text })
    }

    private static func hasPostcode(_ find: CardPlaceFind, _ typed: String) -> Bool {
        !codes(Token.all(typed)).intersection(codes(Token.all(find.address))).filter { $0.count == 7 }.isEmpty
    }

    /// The part of a line that names a town and ends in a number: 「東京都新宿区西新宿2-8-1」.
    private static func townWithNumber(_ line: String) -> String? {
        line.split { $0.isWhitespace || "()（）[]［］「」『』【】、，,;；/／|｜。".contains($0) }.map(String.init)
            .first { $0.range(of: #"\p{Han}[都道府県市區区町村郡][^0-9０-９]*[0-9０-９]"#, options: .regularExpression) != nil }
    }

    // MARK: Towns

    /// The letters of an eastern address in front of its street, without country and postcode: 「東京都中央区」. Nil when the street is not in it.
    private static func letters(_ address: String, before street: [Token]) -> String? {
        let tokens = Token.all(address)
        var letters = tokens.filter { !$0.isNumber }.map(\.text).joined()
        if !street.isEmpty {
            guard let at = Token.range(of: street, in: tokens) else { return nil }
            letters = tokens[..<at.lowerBound].filter { !$0.isNumber }.map(\.text).joined() + tokens[at.lowerBound].dropping(suffix: street[0]).text
        }
        return letters.replacingOccurrences(of: "^(?:日本国?|中国|台湾|대한민국)(?=.+[都道府県省市区시도])", with: "", options: .regularExpression)
    }

    /// Behind one of these a new name begins in an eastern address: 東京都|中央区, 大阪府|大阪市|中央区.
    private static let ends = Set("都道府県省市区郡시도군구")
    private static let cities = ends.subtracting("区郡군구")
    /// The names that two cities of Japan have.
    private static let twice: Set<String> = ["府中市", "伊达市"]

    private static func hasPrefecture(_ region: String) -> Bool {
        region.range(of: #"^(?:东京都|北海道|京都府|大阪府|\p{Han}{2,3}県|\p{Han}{2,3}省|..(?:특별|광역)시)"#, options: .regularExpression) != nil
    }

    /// The end of `region` (「東京都中央区」) that the typed words end with too, whole: no part of a longer word (「北町田市」 is not 町田市) and
    /// not behind another town (「大阪市 中央区」 is not the one in Tokyo). `isOnly`: no other town is called that, for its prefecture was
    /// typed, or it is a city (only two names of cities are twice on the map of Japan).
    private static func ending(_ region: String, of typed: [String]) -> (name: String, isOnly: Bool)? {
        let text = typed.joined(), letters = Array(region)
        for i in letters.indices where i == 0 || ends.contains(letters[i - 1]) {
            let name = String(letters[i...]), at = text.count - name.count
            guard name.count >= 2, text.hasSuffix(name) else { continue }
            if i > 0 {
                guard let word = typed.indices.first(where: { typed[..<$0].joined().count == at }),
                      word == 0 || typed[word - 1].last.map(ends.contains) != true else { return nil }
            }
            let isCity = (i == 0 || "都道府県省".contains(letters[i - 1])) && name.contains("市") && !twice.contains(where: name.hasPrefix)
            return (name, isCity || i == 0 && hasPrefecture(region))
        }
        return nil
    }

    /// One part of a western address, between commas.
    private struct Part {
        enum Kind { case town, state, country }
        var text: String
        var kind: Kind
    }

    /// The parts of "350 5th Ave, New York, NY 10118, United States" that have letters, without the street.
    private static func parts(_ address: String, without street: [Token]) -> [Part] {
        let raw = address.components(separatedBy: CharacterSet(charactersIn: ",،、\n")), name = street.map(\.short)
        var tokens = raw.enumerated().flatMap { n, piece in Token.all(piece).map { (piece: n, token: $0) } }
        if !name.isEmpty, let at = tokens.indices.first(where: { tokens[$0...].prefix(name.count).map(\.token.short) == name }) { tokens.removeSubrange(at..<(at + name.count)) }
        return raw.indices.flatMap { n -> [Part] in
            let words = tokens.filter { $0.piece == n && !$0.token.isNumber }.map(\.token.text)
            guard !words.isEmpty else { return [] }
            if n > 0, n == raw.count - 1 { return [Part(text: words.joined(), kind: .country)] }
            // NY, NSW, ON: of a state only the first letters are written, large.
            guard raw[n].split(separator: " ").last(where: { !$0.contains(where: \.isNumber) })?.range(of: "^[A-Z]{2,3}$", options: .regularExpression) != nil else {
                return [Part(text: words.joined(), kind: .town)]
            }
            return (words.count > 1 ? [Part(text: words.dropLast().joined(), kind: .town)] : []) + [Part(text: words.last!, kind: .state)]
        }
    }

    /// The neighbouring parts that are together `words`: "New York NY" is two.
    private static func run(_ words: String, in parts: [Part]) -> ClosedRange<Int>? {
        guard !words.isEmpty else { return nil }
        for i in parts.indices {
            var text = ""
            for j in i..<parts.count {
                text += parts[j].text
                if text == words { return i...j }
            }
        }
        return nil
    }

    /// The typed text between its commas, brackets and lines.
    private static func pieces(_ typed: String) -> [[Token]] {
        typed.split { $0.isNewline || ",،;()（）[]、，；|".contains($0) }.map { Token.all(String($0)) }.filter { !$0.isEmpty }
    }

    // MARK: A town alone

    /// `find` is a town, a ward or a quarter and what was typed is its own name whole: 「銀座」, 「京都」 for 京都市, 「大阪市北区」. In other letters
    /// only with what lies around it ("Paris, France"): Remote is in Oregon, and Paris in Texas too.
    private static func area(_ find: CardPlaceFind, typed: String) -> Town? {
        // (Of a country or a prefecture the name is the whole address: シンガポール, 九州. And 「博多駅」 is a quarter too, half a kilometre from the
        // station that people mean.)
        guard isArea(find), !find.isWide, fold(find.address) != fold(find.name), !find.name.hasSuffix("駅"), !find.name.contains(where: Token.isDigit),
              let whole = letters(find.address, before: []) else { return nil }
        return isEastern(find, whole) ? easternArea(whole, typed) : latinArea(parts(find.address, without: []), typed)
    }

    /// 「東京都中央区, 銀座」: the name stands at the end. (「パリ, フランス」 is written like "Paris, France".)
    private static func isEastern(_ find: CardPlaceFind, _ whole: String) -> Bool { whole.contains(where: Token.isEastern) && whole.hasSuffix(fold(find.name)) }

    private static func easternArea(_ whole: String, _ typed: String) -> Town? {
        let text = Token.all(typed), words = text.map(\.text)
        guard !text.contains(where: \.isNumber) else { return nil }
        if let end = ending(whole, of: words), end.name == words.joined() { return Town(typed: words, isOnly: end.isOnly) }
        // 「京都」 is 京都市; 「銀座」 is not 銀座町, and 「本部」 (the head office) not 本部町 in Okinawa.
        guard let last = whole.last, ends.contains(last),
              ending(String(whole.dropLast()), of: words)?.name == words.joined() else { return nil }
        return Town(typed: words, isOnly: false)
    }

    private static func latinArea(_ parts: [Part], _ typed: String) -> Town? {
        let pieces = pieces(typed), words = pieces.map { $0.map(\.text).joined() }, runs = words.compactMap { run($0, in: parts) }
        guard pieces.count > 1, !pieces.joined().contains(where: \.isNumber), let first = runs.first, first.lowerBound == 0, runs.count == words.count else { return nil }
        return Town(typed: words, isOnly: runs.contains { $0.contains { parts[$0].kind == .state } })
    }

    /// Whether the service's list has the area `find` and no other one that is called so. What lies in it or around it is no other one (京都府
    /// around 京都市). A full list says nothing: 「駅前」, 「西口」 and 「朝日」 are quarters somewhere, and 「銀座」 is one in a dozen cities.
    static func isOnlyArea(_ find: CardPlaceFind, typed: String, among names: [CardPlaceName]) -> Bool {
        guard names.count < fullList, area(find, typed: typed) != nil, let whole = letters(find.address, before: []) else { return false }
        let isEastern = isEastern(find, whole), own = Set(parts(find.address, without: []).map(\.text))
        var isThere = false
        for line in names where !line.title.contains(where: Token.isDigit) {
            if isEastern {
                guard let place = letters(line.place + " " + line.title, before: []), easternArea(place, typed) != nil else { continue }
                guard place.hasPrefix(whole) || whole.hasPrefix(place) else { return false }
                isThere = isThere || place == whole
            } else {
                let place = parts(line.title + ", " + line.place, without: [])
                guard latinArea(place, typed) != nil else { continue }
                guard Set(place.map(\.text)) == own else { return false }
                isThere = true
            }
        }
        return isThere
    }

    // MARK: The name

    /// Stations, hospitals, museums … : what people name when they say where to meet. (Raw values: some are newer than iOS 17.) Parks,
    /// schools, libraries and shops are not here, their names repeat from town to town.
    private static let landmark = "MKPOICategoryLandmark"
    private static let known: Set<String> = Set([
        "Airport", "AirportTerminal", "AmusementPark", "Aquarium", "Castle", "ConventionCenter", "Fortress", "Hospital", "Landmark", "Museum",
        "MusicVenue", "NationalMonument", "PublicTransport", "Stadium", "Theater", "University", "Zoo"
    ].map { "MKPOICategory" + $0 })

    /// Pairs of letters that are in names and in addresses everywhere, or name the country, and tell no town.
    private static let common: Set<String> = Set("日本 中国 台湾 대한 한민 민국 中央 公園 公园 病院 医院 学校 大学 市民 会館 会场 広場 空港 駅前 本社 国際 중앙 공원 병원 학교 대학 시청 국제"
        .split(separator: " ").map { plain(String($0)) })

    /// With nothing but a town beside them, words for a place of one's own: 「渋谷オフィス」 and 「横浜校」 are the reader's, not the ones on
    /// the map.
    private static let owned = "オフィス 本社 支社 支店 本店 店 校 営業所 事務所 会議室 教室 スタジオ 办公室 总部 分公司 会议室 사무실 본사 지사 회의실 office headquarters büro studio"
        .split(separator: " ").map { plain(String($0)) }

    private static func isKnown(_ find: CardPlaceFind) -> Bool {
        let own = name(find.name), address = fold(find.address)
        guard !owned.contains(where: { rest(own, without: $0).map(address.contains) == true }) else { return false }
        return find.category.map(known.contains) == true || tellsItsTown(find)
    }

    /// The name has a word of the address in it: 「渋谷区役所」 in 渋谷区, "Rathaus Köln" in Köln.
    private static func tellsItsTown(_ find: CardPlaceFind) -> Bool {
        let name = Token.all(find.name), town = townWords(find.address)
        let words = Set(town.filter { !$0.isEastern }.map(\.text))
        if name.contains(where: { !$0.isNumber && !$0.isEastern && $0.text.count >= 4 && words.contains($0.text) }) { return true }
        return !pairs(name).isDisjoint(with: pairs(town))
    }

    /// The name has the prefecture or the city of the address in it, whole: 東京タワー, 台北101, "London Eye". (Not a quarter or a street: those are
    /// often called after the place, 鼓楼区 and "Plaza Mayor".)
    private static func hasItsCity(_ find: CardPlaceFind) -> Bool {
        if find.address.contains(where: Token.isEastern) {
            let own = name(find.name), letters = Array(letters(find.address, before: []) ?? "")
            return letters.indices.dropFirst(2).contains { cities.contains(letters[$0]) && own.contains(String(letters[$0 - 2..<$0])) }
        }
        guard let city = parts(find.address, without: []).last(where: { $0.kind == .town }) else { return false }
        return run(city.text, in: Token.all(find.name).map { Part(text: $0.text, kind: .town) }) != nil
    }

    /// Whether the name could have come from any part of that address (三田 from 東京都港区三田 too), also when it is written in Latin letters.
    private static func isTold(_ name: String, by address: String) -> Bool {
        let read = sound(reading(name))
        return !pairs(Token.all(name)).isDisjoint(with: pairs(townWords(address)))
            || Token.all(address).contains { !$0.isNumber && !$0.isEastern && $0.text.count >= 4 && (name.contains($0.text) || read.contains(sound($0.text))) }
    }

    /// The words of an address without its street's number, its building and its country.
    private static func townWords(_ address: String) -> [Token] {
        if address.contains(where: Token.isEastern) {
            // 「〒150-8510, 東京都渋谷区, 渋谷2丁目21-1 ヒカリエ」: what stands before the street's number.
            let tokens = Token.all(address).drop { $0.isNumber }
            return Array(tokens.prefix { !$0.isNumber })
        }
        let parts = withoutCountry(address).components(separatedBy: ",")
        let street = parts.count > 1 && parts[0].contains(where: \.isNumber)
        return parts.dropFirst(street ? 1 : 0).flatMap { Token.all($0) }.filter { !$0.isNumber }
    }

    private static func withoutCountry(_ address: String) -> String {
        let parts = address.components(separatedBy: ",")
        return parts.count > 1 && !address.contains(where: Token.isEastern) ? parts.dropLast().joined(separator: ",") : address
    }

    /// What is left of `typed` when `name` is taken out of it at one end; nil when it is not there or nothing is left.
    private static func rest(_ typed: String, without name: String) -> String? {
        guard typed.count > name.count else { return nil }
        if typed.hasPrefix(name) { return String(typed.dropFirst(name.count)) }
        if typed.hasSuffix(name) { return String(typed.dropLast(name.count)) }
        return nil
    }

    /// What was typed beside the name is in the place's address, whole (「東京タワー 東京都港区」, "Brandenburger Tor, Berlin"; 「京都」 is not in 東京都).
    private static func hasTown(_ find: CardPlaceFind, _ typed: String) -> Bool {
        guard let words = rest(typed, without: name(find.name)), !common.contains(words), fold(withoutCountry(find.address)).contains(words) else { return false }
        let town = words.filter(\.isLetter)
        guard town.contains(where: Token.isEastern) else { return town.count >= 4 && run(town, in: parts(find.address, without: [])) != nil }
        let tokens = Token.all(find.address).filter { !$0.isNumber }.map(\.text), letters = Array(tokens.joined()), starts = tokens.indices.map { tokens[..<$0].joined().count }
        return town.count >= 2 && letters.indices.contains { i in
            (starts.contains(i) || i > 0 && ends.contains(letters[i - 1])) && String(letters[i...]).hasPrefix(town)
        }
    }

    /// Beside the name stands a town that is the only one of its name: with its prefecture or state, or a Japanese city. (「北区」 is in a
    /// dozen cities, and Newport in Wales and in Rhode Island.)
    private static func hasOnlyTown(_ find: CardPlaceFind, _ question: String) -> Bool {
        let typed = fold(question)
        guard hasTown(find, typed), let town = rest(typed, without: name(find.name)) else { return false }
        if town.contains(where: Token.isEastern) {
            return hasPrefecture(town) || town.contains("市") && !twice.contains(town)
        }
        let parts = parts(find.address, without: [])
        return run(town, in: parts)?.contains { parts[$0].kind == .state } == true
    }

    /// What was typed behind the name is a floor of the place (「渋谷ヒカリエ 8F」, 「11階 ホール」).
    private static func isFloor(_ words: String) -> Bool {
        words.range(of: "^" + floor, options: .regularExpression) != nil
    }

    /// A town, a ward, a quarter: its name is its address. A pin in its middle says nothing, and 「中央区」 is in a dozen cities.
    private static func isArea(_ find: CardPlaceFind) -> Bool {
        find.category == nil && townWords(find.address).map(\.text).joined().contains(name(find.name))
    }

    /// Whether the two addresses share a town: 「東京都渋谷区, 渋谷」 and 「〒150-0043, 東京都渋谷区, 道玄坂1丁目1-1」. Nil when `one` does not say
    /// it: nothing in it, or only a postcode where `other` has none.
    private static func isSameTown(_ one: String, _ other: String, name: String) -> Bool? {
        func towns(_ address: String) -> [String] {
            withoutCountry(address).components(separatedBy: ",").map { part in
                // (「700台灣臺南市中西區」 and 「700006台灣台南市中西區民族路二段212號」: in Taiwan and China the postcode is not between commas.)
                part.contains(where: Token.isEastern) ? String(fold(part).drop(while: \.isNumber))
                    : fold(part.split(separator: " ").filter { !$0.contains(where: \.isNumber) }.joined())
            }.filter { $0.contains(where: \.isLetter) && $0 != name }
        }
        let code = codes(Token.all(one)), otherCode = codes(Token.all(other)), first = towns(one), second = towns(other)
        if !code.isDisjoint(with: otherCode) { return true }
        if first.isEmpty, code.isEmpty || otherCode.isEmpty { return nil }
        if one.contains(where: Token.isEastern) {
            guard let a = first.first, let b = second.first else { return false }
            return a.hasPrefix(b) || b.hasPrefix(a)
        }
        return other.contains(where: Token.isEastern) ? isRead(first, other) : first.contains(where: second.contains)
    }

    /// Whether the towns of a list's line in Latin letters ("Meieki, Nakamura, Nagoya, Aichi, Japan") are those of a Japanese address
    /// (「愛知県名古屋市中村区, 名駅」), read from the prefecture on. (On some phones in Japanese half of the list is written so.)
    private static func isRead(_ latin: [String], _ address: String) -> Bool {
        var rest = address.components(separatedBy: ",").first { $0.contains(where: Token.isEastern) }?.trimmingCharacters(in: .whitespaces) ?? "", towns: [String] = []
        for part in "^(?:東京都|北海道|京都府|大阪府|.{2,3}県) ^.+?郡(?![山市]) ^.+?市(?!市) ^.+?区 ^.+?[町村]".components(separatedBy: " ") {
            guard let range = rest.range(of: part, options: .regularExpression) else { continue }
            towns.append(String(rest[range]))
            rest.removeSubrange(range)
        }
        return latin.count > 1 && towns.count > 1 && zip(latin.reversed(), towns).allSatisfy { typed, town in
            // (中区 alone is read "chuuku", 中 "naka".)
            let typed = sound(typed), whole = sound(reading(town))
            return typed == sound(reading(String(town.dropLast()))) || whole.hasPrefix(typed)
                && ["", "to", "do", "fu", "ken", "gun", "shi", "ku", "machi", "cho", "mura", "son"].contains(String(whole.dropFirst(typed.count)))
        }
    }

    // MARK: Letters

    /// Small, narrow, without accents, and one form for the two of a Chinese character.
    static func plain(_ text: String) -> String {
        let low = text.precomposedStringWithCompatibilityMapping.lowercased().replacingOccurrences(of: "ß", with: "ss")
        let bare = low.decomposedStringWithCanonicalMapping.unicodeScalars.filter { !(0x300...0x36F).contains($0.value) }
        let whole = String(String.UnicodeScalarView(bare)).precomposedStringWithCanonicalMapping
        return (whole.applyingTransform(StringTransform("Traditional-Simplified"), reverse: false) ?? whole).replacingOccurrences(of: "strasse", with: "str")
    }

    /// The letters and digits alone, for comparing names.
    static func fold(_ text: String) -> String {
        plain(text).filter { $0.isLetter || $0.isNumber }
    }

    /// Every two neighbouring letters of the eastern words, without those that tell no town.
    private static func pairs(_ tokens: [Token]) -> Set<String> {
        var pairs: Set<String> = []
        for token in tokens where token.isEastern {
            let letters = Array(token.text)
            for i in letters.indices.dropLast() where !Token.isKana(letters[i]) && !Token.isKana(letters[i + 1]) { pairs.insert(String(letters[i...i + 1])) }
            // A town in kana (さいたま, つくば) is known by three letters.
            for i in letters.indices.dropLast(2) where letters[i...i + 2].allSatisfy(Token.isHiragana) { pairs.insert(String(letters[i...i + 2])) }
        }
        return pairs.subtracting(common)
    }

    private static func distance(_ one: CardCoordinate, _ other: CardCoordinate) -> Double {
        let metres = 111_320.0
        let north = (one.latitude - other.latitude) * metres
        let east = (one.longitude - other.longitude) * metres * cos(one.latitude * .pi / 180)
        return (north * north + east * east).squareRoot()
    }

    /// A run of letters or a number (1-9-1, however it was written: １丁目９番１号, 1−9−1).
    private struct Token: Equatable {
        var text: String
        var isNumber: Bool

        var digits: String { text.filter(\.isNumber) }
        /// As the map service writes the words of a street: 5th Ave for Fifth Avenue.
        var short: String { Token.short[text] ?? text }
        /// A number of a postcode's length; a house has fewer digits.
        var isPostcode: Bool { isNumber && digits.count >= 4 && text.allSatisfy { $0.isNumber || $0 == "-" } }
        var isEastern: Bool { text.contains(where: Token.isEastern) }

        /// 0 to 9, also wide ones. (For Swift 京, 千 and 三 are numbers too.)
        static func isDigit(_ letter: Character) -> Bool { letter.unicodeScalars.allSatisfy { $0.properties.numericType == .decimal } }
        private static let short = Dictionary(uniqueKeysWithValues: (
            "street=st saint=st avenue=ave av=ave road=rd drive=dr lane=ln boulevard=blvd place=pl square=sq court=ct terrace=ter highway=hwy parkway=pkwy "
                + "north=n south=s east=e west=w northeast=ne northwest=nw southeast=se southwest=sw "
                + "first=1st second=2nd third=3rd fourth=4th fifth=5th sixth=6th seventh=7th eighth=8th ninth=9th tenth=10th"
        ).split(separator: " ").map { $0.split(separator: "=").map(String.init) }.map { ($0[0], $0[1]) })

        static func isKana(_ letter: Character) -> Bool { letter.unicodeScalars.allSatisfy { (0x3040...0x30FF).contains($0.value) } }
        static func isHiragana(_ letter: Character) -> Bool { letter.unicodeScalars.allSatisfy { (0x3041...0x309F).contains($0.value) } }
        /// Written without spaces: Chinese characters, kana, hangul.
        static func isEastern(_ letter: Character) -> Bool {
            letter.unicodeScalars.contains { (0x3041...0x30FF).contains($0.value) || (0x3400...0x9FFF).contains($0.value) || (0xAC00...0xD7A3).contains($0.value) }
        }

        func dropping(suffix token: Token) -> Token { Token(text: String(text.dropLast(token.text.count)), isNumber: isNumber) }

        static func all(_ text: String) -> [Token] {
            var line = plain(text)
            for (pattern, by) in [
                (#"no\.\s*(?=[0-9])"#, ""),
                // 二丁目三番地 → 2丁目3番地.
                ("(?:[一二三四五六七八九]?十[一二三四五六七八九]?|[一二三四五六七八九])(?=丁目|番地|番|号)", "#"),
                (#"(?<=[0-9])\s*(?:丁目|番地の|番地|番|号|[のノ]|[-‐-―−ー~〜])\s*(?=[0-9])"#, "-"),
                (#"(?<=[0-9])(?:丁目|番地|番|号)"#, " ")
            ] {
                line = by == "#" ? numerals(line, pattern) : line.replacingOccurrences(of: pattern, with: by, options: .regularExpression)
            }
            var tokens: [Token] = []
            for word in line.split(whereSeparator: { !($0.isLetter || $0.isNumber || $0 == "-") }) {
                // "221b" is a number, "42nd" the name of a street, 「北1条西2」 is four.
                if !word.contains(where: isEastern) {
                    for part in word.contains(where: \.isLetter) ? word.split(separator: "-") : [word] where part.contains(where: { $0.isLetter || $0.isNumber }) {
                        tokens.append(Token(text: String(part), isNumber: part.contains(where: \.isNumber)
                            && part.range(of: "^[0-9]+(?:st|nd|rd|th)$", options: .regularExpression) == nil))
                    }
                    continue
                }
                var run = "", number = false
                func close() {
                    let text = run.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
                    if !text.isEmpty { tokens.append(Token(text: text, isNumber: number)) }
                    run = ""
                }
                for letter in word {
                    let digit = letter.isASCII && letter.isNumber || letter == "-" && number
                    if digit != number { close() }
                    number = digit
                    run.append(letter)
                }
                close()
            }
            return tokens
        }

        private static func numerals(_ line: String, _ pattern: String) -> String {
            var line = line
            let digits = Dictionary(uniqueKeysWithValues: zip("一二三四五六七八九", 1...9))
            while let range = line.range(of: pattern, options: .regularExpression) {
                let word = line[range], parts = word.split(separator: "十", omittingEmptySubsequences: false)
                let number = parts.count == 2 ? (parts[0].first.flatMap { digits[$0] } ?? 1) * 10 + (parts[1].first.flatMap { digits[$0] } ?? 0)
                    : word.first.flatMap { digits[$0] } ?? 0
                line.replaceSubrange(range, with: String(number))
            }
            return line
        }

        /// Where the tokens of a name stand in a text: the first one may end a longer word (東京都新宿区西新宿 2-8-1), the others are whole.
        static func range(of name: [Token], in text: [Token]) -> Range<Int>? {
            guard !name.isEmpty, name.count <= text.count else { return nil }
            return (0...(text.count - name.count)).first { start in
                name.indices.allSatisfy { i in
                    let token = text[start + i]
                    return token.isNumber == name[i].isNumber && (i == 0 && !token.isNumber ? token.text.hasSuffix(name[i].text) : token.text == name[i].text)
                }
            }.map { $0..<($0 + name.count) }
        }
    }
}

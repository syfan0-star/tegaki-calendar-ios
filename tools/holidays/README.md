# tools/holidays — 祝日データの作り方

アプリが持っている世界の祝日のデータ（`TegakiKit/HolidayData/`）は、python-holidays（Vacanza Team と貢献者、MIT ライセンス）から、この中の `gen.py` で作ります。契約は `docs/M7B_CONTRACT.md` の §5（データの形は §5.2、毎年の更新は §5.11）。日本の祝日はアプリの計算（`JapaneseHolidays`）なので、このデータの日本の分は英語などの名前にだけ使います。

| ファイル | 役目 |
| --- | --- |
| `gen.py` | python-holidays → `TegakiKit/HolidayData`（国ごとのファイル・`index.json`・`SOURCE.json`・ライセンス 2 つ） |
| `requirements.txt` | 使う python-holidays と依存の版と wheel の sha256（`--require-hashes` 用） |
| `iso_regions.swift` / `iso-regions.txt` | Foundation の 2 字の地域の一覧（と日本語の名前）。ここにある国だけを書く（"UK" は GB の別名なので書かない） |
| `summarize.py` | 2 つの HolidayData を比べて、国ごとの変化を日本語で 1 行ずつ出す |
| `supplements/<国>-<年>.json` | ライブラリにまだ無い政府の発表（下の「公式の発表で足す」）。今は `CN-2027.json` |

## 使う物（リポジトリの外に置く）

- Python 3.10 以上（python-holidays 0.107 の `Requires-Python: >=3.10`）。1.2 のデータは Python 3.12.16（python-build-standalone 20261026、`~/.local/share/tegaki-python/python`）で作った。この Mac のもとからある `/usr/bin/python3` は 3.9.6 なので使えない（`gen.py` 以外の `summarize.py` は 3.9 で動く）。
- wheel 3 つ（`requirements.txt` のとおり）: `holidays-0.107-py3-none-any.whl`・`python_dateutil-2.9.0.post0-py2.py3-none-any.whl`・`six-1.17.0-py2.py3-none-any.whl`。1.2 では `~/.local/share/tegaki-python/holidays-0.107/wheels/` に置いた（2026-11-01 に PyPI から本人の了承で取り寄せたもの）。
- 取り寄せた wheel は data として扱う: その中から何かを走らせない。Python はいつも `-I` で走らせる。

venv の作り方（ネットにつながない）:

```sh
<python3.12> -m venv <venv>          # 例: /private/tmp/…/hol3/venv（リポジトリの外）
<venv>/bin/python -I -m pip install --require-hashes --no-index \
    --find-links <wheel のフォルダ> -r tools/holidays/requirements.txt
<venv>/bin/python -I -m pip freeze     # holidays==0.107 / python-dateutil==2.9.0.post0 / six==1.17.0
```

venv を一時フォルダ（`/private/tmp` の下）に置くと、数日で中の `.py` や `pyvenv.cfg` が消えることがある（2026-11-05 に 0.83 の venv で起きた）。`No module named 'holidays'` などで動かなくなったら、消して上の手順で作り直す（wheel と Python は `~/.local/share/tegaki-python/` に残っている）。作り直してもデータは同じになる。

## データを作る

```sh
<venv>/bin/python -I tools/holidays/gen.py TegakiKit/HolidayData
```

- 約 15 秒。venv の版が `requirements.txt` と違うと止まる。`-I` が無いと止まる。
- 書くのは `<国>.json`（1.2 は 250 個）・`index.json`・`SOURCE.json`・`LICENSE-python-holidays.txt`・`CONTRIBUTORS-python-holidays.txt`。中身が同じファイルは書き直さない。ライブラリから消えた国の `<国>.json` は消す。ほかのファイルには触らない。
- 標準エラーに、作った数と注意（訳の照らし合わせで同じ日の名前を使った数、全国と差の無い州の数、州の祝日の出勤日が国と違うもの、ライブラリの警告）が出る。`--report <ファイル>` を付けると、国ごとの年の件数なども JSON で書く（M7B.md の表を作るときに使う。リポジトリには入れない）。
- **2 回作って `diff -r` が空**であることを、作るたびに確かめる（ハッシュの順に頼っていないことの確かめ。`-I` は毎回ちがう乱数でハッシュを作る）:

```sh
rm -rf /tmp/hol-a /tmp/hol-b      # どこでもよい空のフォルダ（リポジトリの外）
<venv>/bin/python -I tools/holidays/gen.py /tmp/hol-a --previous TegakiKit/HolidayData
<venv>/bin/python -I tools/holidays/gen.py /tmp/hol-b --previous TegakiKit/HolidayData
diff -r /tmp/hol-a /tmp/hol-b && echo 同じ
```

- `iso-regions.txt` は 1 回作って commit した物を使う（`swift tools/holidays/iso_regions.swift > tools/holidays/iso-regions.txt`）。macOS が新しくなると地域や名前が変わりうるので、作り直すのはわざとそうするときだけ。

## 作った後の確かめ

```sh
swift build --package-path TegakiKit && swift run --package-path TegakiKit KitChecks
```

KitChecks の「holidays (1.2)」の節（`TegakiKit/Sources/KitChecks/HolidayChecks.swift`）が、日本の祝日が 2000〜2099 年の全部の日で `JapaneseHolidays` と同じこと、`JP.json` の日付が 1,773 日すべて一致すること、答えの分かっている日、全部のファイルが読めて検査を通ること、`SOURCE.json` の sha256、ライセンスの写し（`HolidayDataLicense.mitText`）を確かめる。XCTest は `TegakiKit/Tests/HolidaysTests/WorldHolidaysTests.swift`（CI で走る）。どちらにも「0.107 の値」と書いた期待があり、版を上げると変わりうる。

## 毎年の更新（§5.11）

年に 1 回（12 月ごろ、中国の调休の発表の後）と、臨時の祝日が出たとき。

1. **本人の了承をもらってから**、PyPI から新しい版の wheel を取り寄せる（`pip download --only-binary=:all: holidays==<版>` で依存も。取り寄せる物の出どころ・ファイルの名前・大きさ・置く場所・消し方を書いて聞く。1.2 の「はい」は 1.2 の 1 回だけ）。新しい版の `Requires-Python` と、手元の Python で入るかを見る。
2. `requirements.txt` の版と `--hash=sha256:` を書き換え、新しい venv を作る。
3. 今の `TegakiKit/HolidayData` をリポジトリの外に写す（例 `/tmp/hol-old`）。
4. `gen.py` で作る（上の「データを作る」。`--previous` の既定は出力先の今の `index.json` なので、出力先にそのまま作れば、前の版との `renamed` が作られる）。**2 回作って `diff -r` が空**を確かめる。
5. `python3 -I tools/holidays/summarize.py /tmp/hol-old TegakiKit/HolidayData` の日本語の要約を本人とリードが読む。必ず出るもの: 消えた州・地域のコード（選んでいた端末は国全体になる）、改名された州・地域のコード（旧 → 新）、全国の祝日の件数が 20% 以上変わった年、`lastOfficialYear`（公式の表の最後の年）・`coverage`（データの揃っている年）の変化。
5b. `notice` の 7 か国（0-29）の、今年と来年の政府の公表を 1 次資料で確かめ、データと日ごとに照らす。合っていて、ライブラリの表がその年に届いていない国（調整の日が無い年は表に年が載らない）は、`gen.py` の `PUBLISHED_AND_COMPARED` の年を上げ、`HolidayChecks.swift` の同じ名前の表に公表の日を足して作り直す。照らせない国と合わない国は上げない（その年は「発表前の推定」のまま）。公表があるのにライブラリに無く、調整の日（週末との入れ替え）がある年は、本人の了承をもらってから下の「公式の発表で足す」で足せる。
5c. `supplements/` にファイルがあるとき、新しい版がその年を持っていれば `gen.py` は止まる（下の「ライブラリに入ったら」）。
5d. `gen.py` の頭の表を見る。`CATEGORIES`（香港とマカオは、政府が毎年公表する公眾假期・公眾假日の全部をライブラリの "optional" から取る）: 両政府の今年と来年の表と日ごとに照らし、`HolidayChecks.swift` の `officialDays` にその年を足す。`NAMES_BY_LAW`（台湾の「小年夜」「清明節」）: ライブラリの名前が変わると `gen.py` が止まるので、法律の名前になっていれば行を消す。
6. 改名された州が `index.json` の `renamed` に入っていることを確かめる（記録済みの "XX-旧コード" が何の表示もなく国全体に戻らないように）。消えた州で、本当は改名なのに `renamed` に入っていないもの（新しい版の別名に旧コードが無い）は、`gen.py` を直してから作り直す。
7. `HolidayDataLicense.swift` の `mitText` を新しい `LICENSE-python-holidays.txt` と同じにし、`contributorsURL` の版を直す。`HolidayChecks.swift` と `WorldHolidaysTests.swift` の「0.107 の値」の期待を新しい版で確かめ直す。
8. KitChecks（日本との一致・答えの分かっている日）と CI が緑になってから、アプリの更新として出す。データだけを通信で更新することはしない。

## 公式の発表で足す（supplements）

政府の発表がライブラリ（python-holidays）にまだ入っていない年を、ライブラリに入るまでのあいだだけ足す仕組み。足せるのは `notice` の 7 か国（0-29）の、ライブラリの最後の公式の年の**次の 1 年**だけ、1 国に 1 ファイル。**ライブラリの版を上げるのとは別の、本人の了承が要る変更**（前もっての「ライブラリに入ったら入れてよい」には入らない）。

- ファイル: `tools/holidays/supplements/<国>-<年>.json`。今あるのは `CN-2027.json`（国务院办公厅关于2027年部分节假日安排的通知、国办发明电〔2026〕10号、2026-11-05 発表）。
- 中身（`gen.py` の `Supplement` の説明が正）:
  - `notice`: 題・文号・発表日・URL（https）。写し（`mirror`）と読んだ日（`read`）は任意。
  - `arrangement`: 発表の各項を書いてあるとおりに。祝日の名前、休みの最初と最後の日（`off`）、「共 N 天」の N（`days`）、その項の出勤日（`work`）。
  - `days`: その年の休みの全部を日付の順に `[日付, ライブラリの名前（その国の言葉）, 種類]`。種類は `holiday`（祝日）・`observed`（ライブラリの決まりの補假、「（补假）」）・`rest`（週末と入れ替えた休み）。`rest` の名前はライブラリの型「休息日（由 <出勤日> 调休）」で、休みと出勤日は日付の順に組にする（ライブラリの表がどの年もそうしている）。
  - `workdays`: 出勤日になる週末（补班）を日付の順に。
- `gen.py` がすること:
  1. ファイルの中で照らす: 日付は全部その年。`days` の日は全部 `arrangement` のどれかの範囲の中、範囲の平日は全部 `days` にある（範囲の週末は祝日のときだけ書く）、日数は「共 N 天」と同じ、`workdays` は週末で `arrangement` の出勤日と同じで休みの中に無い。
  2. ライブラリの最後の公式の年がもうその年以上なら止まる（ライブラリが勝つ）。次の年でなければ止まる。
  3. `rest` の組を、その年の分としてライブラリ自身の调休の表に渡す（ライブラリの `static_holidays_classes`）。名前・訳・补假・出勤日は、ライブラリがほかの年と同じ作り方で作る（2026 年と同じ形になる）。
  4. できたその年が `days`・`workdays` と 1 日ずつ同じであること（日付・名前・種類。推定の印は無い）を確かめ、違えば止まる。ライブラリの暦（旧暦の日）や补假の決まりが発表と合わなければここで分かる。
  5. その国の `lastOfficialYear` がその年になる（設定の「発表前の推定」の注意と推定の印が消える）。`<国>.json` の `source` に足したファイルと文号が、`SOURCE.json` の `supplements` にそのファイルの sha256 が入る。ほかの国のファイルは 1 バイトも変わらない（`SOURCE.json` は生成器と変わったファイルの sha256 が変わる）。
- 確かめ: KitChecks の「holidays (1.2)」の CN 2027 の行（24 日の休み・5 日の出勤日・推定なし）、`WorldHolidaysTests.testYearNotes`、アプリの `HolidayChoiceTests`。

### ライブラリに入ったら

新しい版で `gen.py` を走らせると「python-holidays <版> has <年> …」で止まる。ライブラリのその年をこのファイルと照らし（休みの日・名前・出勤日・休みと出勤日の組）、合っていればファイルを消して作り直す（KitChecks の CN 2027 の行はそのまま新しい版の確かめになる）。合わなければ、どちらが発表どおりかを 1 次資料で確かめて本人に知らせる。

## データの形（短く）

1 国 1 ファイル、UTF-8、キーは辞書順、空白なし（§5.2）。日は 2000-01-01 からの日数。

- `langs`: 名前の列の言語（`langs[0]` はその国の言語。ライブラリに無ければ "en"）。`ui`: アプリの 10 言語 → 列の番号（その言語の名前がある物だけ）。
- `names`（列ごとの名前）・`flags`（1 推定、2 振替、4 週末と入れ替えた休み）・`short`（年のマス用の短い名前。違う物だけ。4 の名前はどの画面でもこの字で、`names` の型の `%s` は埋めない）・`substFmt`（入れ替えた日付の書き方。`%Y` `%m` `%d` だけ。読むときの検査にだけ使う）。
- 台湾の中国語と韓国語では、振替（2）の `short` は「補假」「대체 휴일」の語だけ（`OBSERVED_SHORT_IS_THE_LABEL`）。ほかの国と言語は祝日の名前。
- 同じ日の 2 つの名前は、毎年同じ月日の祝日、日が動く祝日、振替の順（`sort_days`）。
- `days`（`[日, 名前の番号, …]`）・`substFrom`（入れ替えた休みの日 → 入れ替えた週末の日）・`workdays`（出勤日になる週末）・`subdivisions`（全国と差のある州・地域だけ。`add`・`addFrom`・`remove`）。
- `index.json`: 国ごとに `code`・`langs`・`ui`・`subdivisions`（`code`・`display`・`names`・`local`）・`renamed`・`lastOfficialYear`・`notice`・`coverage`。
- `coverage`（データの揃っている年、0-30）: その年の祝日の数（名前の種類。週末と入れ替えた休みは数えない）が 2015〜2024 年の中央値の 80% 以上の年が続く範囲のうち、2020 年を含むもの（無ければいちばん長いもの）。基準を下回る年が 1 年だけで、0 件でなく、前後の年が基準以上のときは範囲を切らない（スロバキアの 2026 年）。今年がこの外だと、設定の行に「<年> 年以降のデータがありません」と出る。作り直したら、`summarize.py` の出す `coverage` の変化を必ず読む。

決め方の細かいこと（訳の列の照らし合わせ、推定の後ろ書きの外し方、`coverage` の数え方など）は `gen.py` の先頭の説明に書いた。

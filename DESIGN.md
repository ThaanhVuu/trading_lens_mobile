# DESIGN.md: bộ quy tắc thiết kế app chứng khoán

Áp dụng cho app Flutter (`byte_trading_mobile`), dựng bằng **Cupertino** (`cupertino_ui`), không dùng
Material. Mục tiêu: **hiện đại, tinh tế, đáng tin cậy**. Số liệu phải
đọc được ngay, giao diện không tranh chú ý với dữ liệu.

**Phong cách: neumorphism (soft UI).** Mọi khối cùng màu với nền, phân biệt bằng hai bóng mềm: khối
**nổi** là thứ bấm được hoặc chứa nội dung, khối **lõm** là chỗ nhập liệu hoặc trạng thái "đang chọn".
Dữ liệu dày đặc (bảng giá, danh sách dài, biểu đồ) vẫn **phẳng** bên trong khối.

Bảng màu bên dưới đã kiểm tra tỉ lệ tương phản WCAG (chữ thường cần ≥ 4,5:1). Con số ghi ở cột
"Tương phản" là trên nền chính (`background`).

---

## 1. Nguyên tắc

1. **Dữ liệu là nhân vật chính.** Màu thương hiệu dùng tiết kiệm; màu rực rỡ dành cho tăng/giảm.
2. **Tĩnh lặng, không loè loẹt.** Nền trung tính, khối mềm kiểu neumorphism (xem mục 4). Không
   gradient trang trí, không viền phát sáng, không bóng đổ nào ngoài hai bóng của khối nổi/lõm.
3. **Mật độ vừa phải.** Chứng khoán nhiều số, nhưng mỗi màn hình chỉ có một việc chính. Thở bằng
   khoảng trắng, không nhồi thêm khối.
4. **Số phải thẳng hàng.** Dùng số có độ rộng cố định (tabular figures) và căn phải trong cột.
5. **Màu không phải kênh thông tin duy nhất.** Tăng/giảm luôn kèm dấu `+`/`−` và mũi tên ▲▼.
6. **Nhất quán hơn sáng tạo.** Mọi giá trị (màu, cỡ chữ, khoảng cách) lấy từ token ở mục 2–4,
   không gõ số trực tiếp trong widget.
7. **Giao diện tối là mặc định**, giao diện sáng là bản đầy đủ tương đương (xem mục 2).
8. **Nổi để bấm, lõm để nhập.** Người dùng đoán được chức năng qua hình khối: nút, thẻ bấm được là
   khối nổi; ô nhập, rãnh của điều khiển, mục đang chọn là khối lõm. Không dùng ngược lại.
9. **Bóng không phải tín hiệu duy nhất.** Bóng mềm có tương phản thấp, nên thứ bấm được còn phải có
   chữ/biểu tượng `accent`, thứ nhập được phải có biểu tượng và placeholder.

---

## 2. Màu sắc

### 2.1 Màu nền và chữ (token ngữ nghĩa)

Bộ **sáng: Xanh ngọc**, bộ **tối: Vàng premium**.

| Nhóm | Token | Dark | Light | Dùng cho |
|---|---|---|---|---|
| Nền | `background` | `#211F1B` | `#E4EEEC` | Nền toàn màn hình |
| Nền | `surface` | `#211F1B` | `#E4EEEC` | Khối, thẻ, ô nhập, nút neumorphism. **Trùng `background`**: khối nổi nhờ bóng, không nhờ khác màu |
| Nền | `surfaceElevated` | `#2C2924` | `#F2F7F6` | Bottom sheet, hộp thoại, menu, nhãn giá trên con trỏ, nền khi nhấn một hàng |
| Nền | `outline` | `#3A3630` | `#B4C8C4` | Viền mảnh 1 px, đường phân cách |
| Bóng | `shadowLight` | `#2D2A25` | `#FFFFFF` | Bóng sáng của khối, lệch lên trên trái |
| Bóng | `shadowDark` | `#151410` | `#B4C8C4` | Bóng tối của khối, lệch xuống dưới phải |
| Chữ | `textPrimary` | `#F1ECE2` | `#13302B` | Mã, giá, tiêu đề, chữ người dùng gõ |
| Chữ | `textSecondary` | `#B3AA9A` | `#43594F` | Tên công ty, nhãn, placeholder, thời điểm, trục biểu đồ, tab chưa chọn |
| Nút | `accent` | `#E0B04A` | `#0F766E` | Chữ nút chính, tab chọn, liên kết, con trỏ nhập |
| Nút | `onAccent` | `#211F1B` | `#FFFFFF` | Chữ/biểu tượng đặt trên nền `accent` |
| Trạng thái | `danger` | `#FF6161` | `#C62828` | Lỗi: viền và chữ báo lỗi, hành động nguy hiểm |
| Hệ thống | `statusSuccess` | `#34D27A` | `#0F7A3D` | Trạng thái hệ thống/admin: hoàn tất, đang hoạt động |
| Hệ thống | `statusWarning` | `#F5C542` | `#B45309` | Trạng thái hệ thống/admin: cảnh báo, tạm dừng, hết hạn |
| Hệ thống | `statusInfo` | `#60A5FA` | `#1D4ED8` | Trạng thái hệ thống/admin: đang chạy, thông tin |

Tương phản trên `background` (dark / light): `textPrimary` 14,0 / 11,9; `textSecondary` 7,2 / 6,4;
`accent` 8,2 / 4,6; `danger` 5,6 / 4,8. Trên `surfaceElevated` mọi màu chữ vẫn ≥ 4,9.
`onAccent` trên `accent`: 8,2 / 5,5.

Chỉ có **hai cấp chữ** (`textPrimary`, `textSecondary`); không có cấp thứ ba.

`danger` hiện cùng tông với `down` nhưng là **token riêng**: lỗi và giá giảm là hai ý nghĩa khác nhau,
đổi màu một bên không được kéo theo bên kia.

### 2.2 Màu thị trường (quy ước sàn Việt Nam)

Màu cố định theo trạng thái giá, **theo quy ước bảng giá Việt Nam, khác với quy ước Mỹ/Âu**. Không
đảo, không dùng màu này cho mục đích khác.

| Trạng thái | Token | Dark | Light | Tương phản (dark / light) |
|---|---|---|---|---|
| Tăng | `up` | `#34D27A` | `#0F7A3D` | 8,3 / 4,6 |
| Giảm | `down` | `#FF6161` | `#C62828` | 5,6 / 4,7 |
| Tham chiếu (không đổi) | `ref` | `#F5C542` | `#8A5300` | 10,1 / 5,3 |
| Giá trần | `ceil` | `#D08BFF` | `#7E22CE` | 6,9 / 5,9 |
| Giá sàn | `floor` | `#4FD1E8` | `#0B6680` | 9,1 / 5,5 |

Quy tắc dùng:
- Giá, % thay đổi, mũi tên, nến đều lấy màu từ bảng này theo trạng thái so với giá tham chiếu.
- Nền chip thay đổi giá: màu tương ứng ở độ mờ **14–16 %** trên `surface`, chữ màu đầy đủ.
- Không dùng `up` làm màu nút hoặc thương hiệu, tránh hiểu nhầm là "tăng".
- Giá đứng yên (đúng tham chiếu) dùng `ref`, không dùng xám.

### 2.3 Màu biểu đồ

| Phần tử | Màu |
|---|---|
| Nến tăng / giảm | `up` / `down` (nến rỗng hay đặc: đặc cho cả hai, đơn giản nhất) |
| Khối lượng | Cùng màu nến, độ mờ 35 % |
| Lưới ngang | `outline` độ mờ 60 %, không lưới dọc |
| Trục, nhãn | `textSecondary` |
| Nến đang chọn | Dải `textSecondary` mờ 18 % và nét đứt dọc |
| Đường chỉ báo 1 / 2 / 3 | `accent` / `#FF9F43` / `#9AA6BC` (dark); đậm hơn một nấc ở light. Không dùng màu `up`/`down` cho chỉ báo. |
| Đường giá tham chiếu | `ref`, nét đứt mảnh |

---

## 3. Chữ

- **Phông:** Inter. Hỗ trợ tiếng Việt đầy đủ dấu và có số tabular. Nhúng file phông vào app (thư mục
  `assets/fonts`) để chạy offline và không phụ thuộc mạng; không tải lúc chạy.
- **Số:** bắt buộc bật `FontFeature.tabularFigures()` cho mọi con số trong danh sách, bảng giá, biểu
  đồ để các chữ số thẳng cột.
- Chữ **không** viết hoa toàn bộ trừ mã chứng khoán (`VNM`, `HPG`) và nhãn thị trường (`HOSE`).

### Thang cỡ chữ

| Vai trò | Cỡ / dòng | Đậm | Dùng cho |
|---|---|---|---|
| `displayPrice` | 32 / 36 | 600 | Giá lớn ở màn chi tiết mã |
| `title` | 20 / 28 | 600 | Tiêu đề màn hình |
| `headline` | 16 / 24 | 600 | Mã chứng khoán, tiêu đề thẻ |
| `body` | 14 / 20 | 400 | Nội dung |
| `bodyNumber` | 14 / 20 | 500, tabular | Giá, khối lượng trong danh sách |
| `label` | 12 / 16 | 500 | Nhãn, chip, thời điểm |
| `caption` | 11 / 14 | 400 | Chú thích dưới biểu đồ |

- Không dùng cỡ dưới 11. Chữ phải co giãn theo cài đặt cỡ chữ hệ thống, kiểm tra tới 200 %.
- Tối đa hai độ đậm trong một khối (400/500 hoặc 500/600).

---

## 4. Khoảng cách, bo góc, độ nổi

- **Lưới 4 px.** Khoảng cách chỉ dùng các bậc: 4, 8, 12, 16, 24, 32, 48.
- Lề ngang màn hình **16** (`AppSpacing.screenH = AppSpacing.lg`, chuẩn hoá bội số 4 px để tối ưu diện tích bảng giá và biểu đồ).
  Khoảng cách giữa hai khối nổi **≥ 12–16**, để bóng không chồng lên nhau. Padding trong thẻ **12–16**.
- **Bo góc:** chip và nút nhỏ 8; thẻ 12; **nút và ô nhập bo tròn hoàn toàn** (`AppRadius.pill`);
  bottom sheet 20 (hai góc trên); avatar và logo tròn.
- **Neumorphism:** khối cùng màu `background`, nổi/lõm nhờ hai bóng ngược chiều.
  - **Nổi** (nút, logo, thẻ): `shadowDark` lệch (+d, +d), `shadowLight` lệch (−d, −d), độ nhoè 2d.
    Mặc định **d = 4** cho thẻ nội dung (vừa khít lề 16); chip d = 3; nút/logo d = 5.
  - **Lõm** (ô nhập, rãnh điều khiển, mục đang chọn, skeleton): hai bóng đó vẽ vào **trong** khối,
    d = 3–4. Flutter không có bóng trong sẵn, dùng `CustomPainter`.
  - **Độ sâu** là thang cố định, không chọn tuỳ ý: 3 (chip, nút nhỏ), 4 (thẻ mặc định), 5 (nút chính, logo).
  - Không lồng quá **hai tầng** (ví dụ thẻ nổi chứa ô lõm là đủ; không thêm khối nổi bên trong ô lõm).
  - Nền tối làm hiệu ứng mờ hơn nền sáng, chấp nhận được, không tăng độ đậm bóng để bù.
  - Bảng giá, danh sách dài, cây phân quyền Admin: **phẳng**, không neumorphism (dễ đọc, nhẹ máy).
- **Viền:** 1 px `outline`, chỉ dùng cho đường phân cách và nơi không dùng được khối nổi/lõm.
- **Vùng chạm tối thiểu 44 × 44** (chuẩn iOS), kể cả khi hình ảnh nhỏ hơn.
- Danh sách: dòng cao **48** (`AppSizes.symbolRowHeight = 48`, khớp `buttonHeight = 48`; mã + tên công ty bên trái; giá + chip thay đổi bên phải); các dòng nằm
  **phẳng** trong một thẻ nổi, phân cách bằng viền mảnh `outline`, không mỗi dòng một khối nổi.

---

## 5. Thành phần

### 5.1 Hàng mã chứng khoán
```
VNM                                   51.100
Vinamilk · HOSE                  ▼ −1,73 %
```
- Trái: mã (`headline`), dòng dưới tên công ty rút gọn + sàn (`label`, `textSecondary`).
- Phải căn phải: giá (`bodyNumber`, `textPrimary`), dưới là chip thay đổi (màu thị trường).
- Hàng **phẳng**, nằm trong thẻ nổi (xem mục 4). Cả hàng bấm được; hiệu ứng nhấn là đổi nền
  `surfaceElevated` trong lúc giữ ngón tay, không có gợn sóng, không biến hàng thành khối lõm.

### 5.2 Chip thay đổi giá
Mũi tên ▲/▼ + giá trị có dấu. Nền màu thị trường 14–16 %, chữ màu đầy đủ, bo 8, chiều cao 24 (lớn theo cỡ chữ của máy).
Giá đứng yên: không có mũi tên, hiện `0,00 %` màu `ref`.
Chip giá là **dữ liệu**, nên phẳng, không có bóng.

### 5.2b Chip lựa chọn (bộ lọc, bật/tắt chỉ báo)
Bo tròn hoàn toàn, cao 32. **Chưa chọn:** khối nổi d = 3, chữ `textSecondary`. **Đang chọn:** khối lõm,
chữ `accent`. Chuyển giữa hai trạng thái có hoạt hình (mục 7).

### 5.3 Biểu đồ nến (màn chi tiết mã)
- Thẻ biểu đồ là **khối nổi** d = 4, bo 12, chiếm phần trên; nến và khối lượng vẽ **phẳng** bên trong.
  Khối lượng chiếm khoảng 20 % chiều cao.
- Dải chọn khung thời gian: `1m 5m 15m 30m 1H 1D 1W 1M` (khớp khung nến kỹ thuật của backend `/symbols/{code}/chart`). Tự dựng theo
  neumorphism thay cho `CupertinoSlidingSegmentedControl`: một **rãnh lõm** bo tròn chứa các mục, mục
  đang chọn là một **viên nổi** bên trong rãnh, chữ `accent`; mục khác chữ `textSecondary`.
- Chạm một nến để chọn (chạm lại để bỏ), giữ và rê để lướt, nút ‹ › sang nến kề. Bảng Mở/Cao/Thấp/Đóng/%/KL
  nằm cố định phía trên biểu đồ, chưa chọn thì là nến cuối.
- Chỉ báo bật tắt bằng chip lựa chọn (5.2b) phía dưới; mặc định chỉ hiện nến + khối lượng.
- Ghi rõ nguồn dữ liệu và thời điểm cập nhật ở cuối thẻ (`caption`).

### 5.4 Nút
| Loại | Kiểu | Dùng cho |
|---|---|---|
| Chính | Khối **nổi** (`NeuBox`) nền `surface`, chữ `accent` đậm; nhấn thì **lõm** xuống | Một nút chính mỗi màn hình (Đăng nhập) |
| Phụ | Khối nổi, chữ `textPrimary` | Hành động thứ yếu |
| Văn bản | `CupertinoButton` không nền, chữ `accent` | Liên kết, "Quên mật khẩu" |

Cao 52, bo tròn hoàn toàn, d = 5. **Nhấn:** khối nổi chuyển thành lõm (bóng ngoài mờ dần, bóng trong
hiện dần) và thu nhỏ 2 %, thả tay thì nổi lại (mục 7). Trạng thái đang tải: thay chữ bằng
`CupertinoActivityIndicator` nhỏ màu `accent`, nút giữ nguyên kích thước, không nhảy layout.
Vô hiệu: độ mờ 40 %, không có hiệu ứng nhấn.

**Nút biểu tượng** (ẩn/hiện mật khẩu, đổi giao diện, đóng): khối nổi tròn, d = 3–4, vùng chạm ≥ 44.
**Không** dùng `CupertinoButton.filled`: khối tô đặc phá vỡ phong cách; chỉ dùng `accent` cho chữ và
biểu tượng.

### 5.5 Ô nhập
Dùng `CupertinoTextField` bọc trong widget chung `InputField`: khối **lõm**, nền `surface`, bo tròn
hoàn toàn, cao 52. Bên trái biểu tượng đường nét (`textSecondary`, cỡ 20), placeholder `textSecondary`.
Ô lõm có d = 4. Khi chọn: thêm viền `accent` 1,5 px (khối lõm không đổi). Mật khẩu có nút hiện/ẩn
bên phải (nút biểu tượng, 5.4). Vô hiệu khi đang gửi form: độ mờ 55 %.

**Lỗi ô nhập** (trống, sai định dạng): viền `danger` 2 px và dòng lỗi `label` màu `danger` ngay dưới ô,
kèm biểu tượng. Chỉ hiện sau khi bấm nút gửi; gõ lại vào ô thì lỗi của ô đó mất.

(Tạm thời, trước khi có khối lõm: ô phẳng nền `surface` viền `outline`. Viền này chỉ đạt khoảng 1,5:1,
dưới mức 3:1 của mục 9, nên đây không phải thiết kế cuối.)

### 5.5b Gợi ý cho người mới và bố trí thẻ
- Thuật ngữ mới phải có trong `MarketTerm` (`core/widget/hint/`): lời thường, có ví dụ, không hứa lãi.
  Tiêu đề thẻ dùng `SectionTitle(terms: …)`: cả dòng bấm được, hiện dấu (?) màu `accent`, mở bottom sheet.
- Lối sang màn khác gom vào một hàng `QuickActions` (tối đa 4), không xếp nhiều nút lớn chồng nhau trong thẻ.
- Dãy chip dùng `ChipScroller` (một dòng, cuộn ngang), không để xuống dòng.
- Tin nhắn hỏi AI: hai phía đều là khối nổi; tin của người dùng tô `accent`, chữ `onAccent`. Đây là chỗ duy
  nhất tô đặc `accent`.
- Bài học (`feature/learn/`): mỗi bài là đọc, trả lời, làm thử. Lựa chọn là khối nổi, đã chọn thì lõm; đúng
  hay sai phải có biểu tượng và một câu giải thích, không chỉ đổi màu.
- Nội dung do AI viết (bản tin, nhận xét danh mục) luôn có dòng nói rõ là AI viết và không phải khuyến nghị.

### 5.5c Kiểu giao diện
- Sáu kiểu, chọn ở trang Cá nhân: `glass` (mặc định), `neumorphic`, `frost`, `lens` (Liquid Glass 2),
  `tradingView` và `ssi`.
  Sáng/tối chọn riêng.
- `lens` có bố cục y hệt `glass` (có test so từng vị trí), chỉ khác mặt kính: `LensGlass` bẻ cong nền ở mép
  bằng `shaders/lens_surface.frag`. Kính lấy từ ảnh nền dựng sẵn của `LensGround`, không dùng `BackdropFilter`
  cho từng thẻ. Trong hộp thoại và bottom sheet không có nền này nên kính vẽ kiểu đơn giản.
- `tradingView` và `ssi` là kiểu **phẳng** (`FlatSurface`): màu đặc, viền 1 px, góc 4–6, không bóng, thanh tab
  dính đáy. Chỉ mượn màu và hình khối, không dùng logo hay hình ảnh của hai hãng. Nút tô đặc dùng
  `accentFill`, chữ dùng `accent`. Tương phản có test `flat_style_test.dart`.
- Màn hình dùng `AppScaffold`; thẻ, nút, rãnh dùng `Neu*` như thường, các widget này tự vẽ theo kiểu đang
  chọn. Không viết nhánh riêng trong màn hình; màu lấy từ `context.palette` và `context.market`.
- Thẻ kính không dùng `BackdropFilter` (tốn máy, nền vốn đã mượt). Chỉ thanh tab, hộp thoại và bottom sheet
  mới làm mờ thật (`GlassBlur`).
- Màu nền trong suốt của kính sáng phải là **trắng** trong suốt: thanh tiêu đề dựa vào nó để chọn icon trạng
  thái đậm hay nhạt.
- Đổi màu kính phải giữ tương phản 4,5:1, có test `glass_style_test.dart`.

### 5.6 Thanh điều hướng dưới
Dùng `LiquidTabBar` (`core/widget/liquid_glass/`), một viên thuốc kính trong đặt **lơ lửng** phía
trên nội dung, theo kiểu thanh tab YouTube. Đây là **ngoại lệ có chủ đích** với neumorphism: mép
kính bẻ cong nội dung phía sau (`shaders/liquid_glass.frag`, cần Impeller; không có thì chỉ làm mờ).
Tối đa 5 mục, **chỉ biểu tượng**, nhãn dành cho trình đọc màn hình. Mục chọn dùng biểu tượng tô đặc
trên nền bầu dục mờ, cả hai màu `accent`; mục khác trắng (tối) hoặc đen (sáng). Mục hồ sơ là avatar chữ cái khi đã đăng nhập.
Nội dung phía dưới chừa khoảng trống bằng chiều cao thanh để không bị che.

### 5.7 Trạng thái
- **Đang tải:** khung xương (skeleton) là các **khối lõm** nông (d = 2) cùng hình dạng nội dung,
  nhấp nháy rất nhẹ. Không dùng vòng quay toàn màn hình.
- **Rỗng:** biểu tượng đường nét mảnh trong một **vòng tròn lõm** + một câu + một hành động (nút nổi).
  Không dùng ảnh minh hoạ lớn.
- **Lỗi:** câu ngắn nói chuyện gì xảy ra và nút "Thử lại". Hiện thông báo server trả về
  (đã dịch theo ngôn ngữ), không hiện mã lỗi kỹ thuật.
- **Lỗi khi gửi form** (sai tài khoản, mất mạng): hộp thoại **neumorphism** tự dựng, mở bằng
  `showCupertinoDialog`: thẻ nổi d = 6 bo 28, rộng 300; trên cùng là biểu tượng màu `danger` trong một
  vòng tròn lõm; tiêu đề `textPrimary` đậm, một câu mô tả `textSecondary`; một nút OK nổi rộng hết thẻ,
  chữ `accent`. Nền phía sau tối mờ. Không dùng `CupertinoAlertDialog` vì màu hệ thống không khớp bảng màu. Gọi từ `BlocListener`, không gọi trong `build`. Đăng nhập sai không nói rõ sai email hay sai
  mật khẩu. Lỗi từng ô nhập thì không dùng hộp thoại (xem 5.5).
- **Offline / dữ liệu cũ:** thanh nhỏ phía trên nói rõ dữ liệu tới thời điểm nào.

### 5.8 Thanh tiêu đề và làm mới
- Màn ở tab dưới dùng `TabTitle`, để chuyển tab tiêu đề không nhảy chỗ.
- Màn danh sách dùng `CupertinoSliverNavigationBar` (tiêu đề lớn thu nhỏ khi cuộn); màn chi tiết dùng
  `CupertinoNavigationBar` với nút quay lại kiểu iOS. Nền `background`, **không viền dưới** khi ở đầu
  trang; khi nội dung cuộn xuống dưới thanh thì hiện viền 1 px `outline` (hành vi mặc định của iOS).
  Nút trên thanh là chữ hoặc biểu tượng `accent`, không bọc khối nổi.
- Kéo để làm mới dùng `CupertinoSliverRefreshControl`.

### 5.9 Bottom sheet
Mở bằng `showNeuBottomSheet`, bo hai góc trên, có thanh kéo nhỏ ở đỉnh. Nền là `surface` ở kiểu khối nổi (để
khối nổi/lõm bên trong liền màu) và `surfaceElevated` ở kiểu kính. Nền sheet kéo tới mép dưới màn hình, chỉ
nội dung né thanh cử chỉ.

---

## 6. Định dạng số và ngày

Dùng `intl` theo ngôn ngữ của app, không tự ghép chuỗi.

| Dữ liệu | Quy tắc | Ví dụ (vi) |
|---|---|---|
| Giá | **Đồng (VND), số nguyên**, không thập phân, ngăn nghìn bằng dấu chấm; màn chi tiết thêm đơn vị `đ` | `51.100`, `51.100 đ` |
| Thay đổi giá tuyệt đối | Số nguyên đồng, luôn có dấu | `−900` |
| Trục giá biểu đồ | Rút gọn theo nghìn đồng, 1 chữ số thập phân; ghi đơn vị "nghìn đ" ở góc trục | `51,1` |
| % thay đổi | Luôn có dấu, 2 chữ số thập phân | `+1,23 %` |
| Khối lượng | Dấu chấm ngăn nghìn; rút gọn `K`/`M`/`B` ở nơi hẹp | `1.234.500`, `1,2M` |
| Ngày | `dd/MM/yyyy` (vi), trục biểu đồ `dd/MM` hoặc `MM/yy` | `20/11/2026` |
| Giờ | 24 h | `14:45` |

> **Đơn vị giá đã chốt: đồng (VND).** Đã đối chiếu với dữ liệu nạp từ SSI (ví dụ VNM đóng cửa
> 19/11/2026 là `51100`). Toàn app (API, mô hình, giao diện) dùng đồng, không quy đổi sang nghìn đồng
> trừ nhãn trục biểu đồ ở mục 5.3.

---

## 7. Chuyển động

- Thời lượng **150–250 ms**, đường cong ease-out. Không chuyển động nào dài quá 300 ms.
- Chuyển màn hình: trượt ngang kiểu iOS, vuốt từ mép trái để quay lại; bottom sheet trượt từ dưới lên.
  Không xoay, không nảy.
- **Nhấn khối nổi:** nổi → lõm trong **140 ms** ease-out, thu nhỏ 2 %; thả tay đi ngược lại. Chip lựa
  chọn và mục trong rãnh điều khiển dùng cùng thời lượng.
- **Đổi sáng/tối:** màu nền và bóng chuyển dần trong 300–400 ms, không đổi phụt.
- Giá đổi: số nháy nền màu thị trường độ mờ 20 % trong 400 ms rồi trở lại, không làm số "chạy".
- Biểu đồ: vẽ ngay, không hoạt hình vẽ từng cây nến.
- Tôn trọng cài đặt "giảm chuyển động" của hệ thống: tắt mọi hiệu ứng ngoài thay đổi trạng thái.

---

## 8. Biểu tượng và hình ảnh

- Biểu tượng đường nét 1,5–2 px, cỡ 20/24, một bộ duy nhất (`CupertinoIcons` từ gói `cupertino_icons`).
- Không dùng emoji trong giao diện chính thức. Không ảnh nền, không ảnh minh hoạ trang trí.
- Logo công ty (nếu có) là hình tròn 32 nền trung tính, phẳng (nằm trong hàng dữ liệu); bỏ qua nếu
  không có (dùng chữ cái đầu).
- Logo app ở màn đăng nhập: vòng ngoài nổi d = 5, vòng trong lõm, biểu tượng `accent` ở giữa.

---

## 9. Khả năng tiếp cận

- Tương phản chữ ≥ 4,5:1, thành phần giao diện (viền ô, biểu tượng) ≥ 3:1.
- Neumorphism có tương phản hình khối thấp: **không** để bóng là cách duy nhất nhận ra một thành phần
  (nguyên tắc 9). Trạng thái chọn, focus, lỗi luôn có thêm màu `accent`/`danger` hoặc viền.
- Tăng/giảm luôn có mũi tên và dấu, không chỉ màu (người mù màu đỏ-xanh vẫn đọc được).
- Mọi nút có nhãn đọc được bởi trình đọc màn hình. Biểu đồ có tóm tắt bằng chữ ("VNM, đóng cửa 51.100 đồng,
  giảm 1,73 % so với phiên trước").
- Vùng chạm ≥ 44; thứ tự focus đi từ trên xuống dưới, trái sang phải.
- Kiểm tra với cỡ chữ 200 % và ở cả hai giao diện sáng/tối.

---

## 10. Giọng văn

- Ngắn, trung lập, chính xác. Không dùng ngôn ngữ kích động ("bứt phá", "không thể bỏ lỡ").
- Mọi màn hình có dự báo hoặc chỉ báo phải có dòng nhắc: *"Chỉ mang tính tham khảo, không phải lời
  khuyên đầu tư."*
- Thông báo lỗi nói điều người dùng làm tiếp được, không đổ lỗi cho người dùng.

---

## 11. Áp dụng trong Flutter

1. **Một nơi duy nhất cho token:** `core/theme/` gồm `app_colors.dart`, `app_text_styles.dart`,
   `app_spacing.dart`, `app_theme.dart`. Widget không có mã màu hay cỡ chữ gõ tay.
2. **Cupertino không có `ThemeExtension` và `ColorScheme`.** Màu nền/viền/chữ (`AppPalette`) và màu
   thị trường (`MarketColors`: `up`, `down`, `reference`, `ceiling`, `floor`) là class thuần, có bản dark
   và light; lấy bằng `context.palette` và `context.market` (xem `theme_context.dart`).
3. **App là `CupertinoApp.router`** với một `CupertinoThemeData`. Màu trong theme là
   `CupertinoDynamicColor` (một giá trị sáng, một giá trị tối) nên tự theo giao diện hệ thống; có công
   tắc trong cài đặt sau. `CupertinoThemeData` chỉ giữ phần Cupertino hiểu (màu chính, nền màn hình,
   nền thanh, text theme); nút, ô nhập, thẻ tự dựng theo mục 5 từ token.
4. **Số có `fontFeatures: [FontFeature.tabularFigures()]`** nằm trong text style của `bodyNumber`
   và `displayPrice`, không lặp lại ở từng chỗ dùng.
5. **Widget dùng chung** (`NeuBox`, `InputField`, sau này `PriceText`, `ChangeChip`, `SymbolTile`,
   `SectionCard`) đặt ở `core/widget/`,
   mỗi widget nhận dữ liệu thô và tự lo định dạng. Tính năng không tự dựng lại.
6. **Chữ hiển thị lấy từ `AppLocalizations`**, không viết cứng (xem phần đa ngôn ngữ).
7. **Mỗi widget dùng chung có golden test** cho cả dark và light, để thay đổi theme không âm thầm
   làm vỡ giao diện.
8. **Neumorphism tự dựng, không dùng package ngoài.** Ba widget nền tảng ở `core/widget/neu/`:
   `NeuBox` (khối nổi, `BoxShadow` hai bóng), `NeuInset` (khối lõm, `CustomPainter`), `NeuPressable`
   (nổi → lõm khi nhấn, có hoạt hình). Màu và bóng lấy từ `context.palette`; độ sâu theo thang ở mục 4.

---

## 12. Danh sách kiểm tra trước khi xong một màn hình

- [ ] Không có mã màu, cỡ chữ, khoảng cách viết tay; chỉ dùng token.
- [ ] Tăng/giảm có mũi tên và dấu, không chỉ màu.
- [ ] Số thẳng cột (tabular), căn phải trong danh sách.
- [ ] Có đủ ba trạng thái: đang tải, rỗng, lỗi.
- [ ] Chạy tốt ở cả dark và light; bóng vẫn nhìn thấy ở nền tối.
- [ ] Nổi cho thứ bấm được, lõm cho thứ nhập được; dữ liệu dày đặc để phẳng.
- [ ] Lề ngang 24, khoảng cách giữa các khối nổi ≥ 16; không lồng quá hai tầng.
- [ ] Vùng chạm ≥ 44; đọc được ở cỡ chữ 200 %.
- [ ] Mọi chữ lấy từ `AppLocalizations`.
- [ ] Có dòng nhắc "không phải lời khuyên đầu tư" nơi hiển thị chỉ báo/dự báo.

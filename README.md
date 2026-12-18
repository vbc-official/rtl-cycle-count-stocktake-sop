# Quy trình kiểm kê kho định kỳ và kiểm kê luân phiên (Cycle Count)

> **Nhóm chuyên môn:** Bán lẻ, POS, Kho vận & Chuỗi cung ứng | **Kho độc lập:** `vbc-official/rtl-cycle-count-stocktake-sop` | **Giấy phép:** MIT

Xây dựng quy trình chuẩn (SOP) cho cả kiểm kê toàn phần định kỳ và kiểm kê luân phiên hàng ngày/tuần (Cycle Count) theo nhóm ABC, giúp duy trì độ chính xác tồn kho trên 99% mà không cần đóng cửa kho.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Quy trình kiểm kê kho định kỳ và kiểm kê luân phiên (Cycle Count)** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Số liệu tồn kho trên phần mềm POS/WMS thường xuyên lệch so với thực tế trên kệ dẫn đến hủy đơn hoặc thất thoát không rõ nguyên nhân.
- Doanh nghiệp muốn chuyển từ việc đóng cửa kiểm kê cuối năm đầy mệt mỏi sang kiểm kê luân phiên (Cycle Count) liên tục.
- Cần quy trình kiểm kê minh bạch, có phân tách vai trò (đếm mù, giám sát, đối chiếu) phục vụ kiểm toán hoặc quyết toán thuế.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `rtl-cycle-count-stocktake-sop` để thực hiện: Quy trình kiểm kê kho định kỳ và kiểm kê luân phiên (Cycle Count)."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Quy trình kiểm kê kho định kỳ và kiểm kê luân phiên (Cycle Count)."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Quy trình kiểm kê kho định kỳ và kiểm kê luân phiên (Cycle Count)."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Luật Kế toán số 88/2015/QH13 (Điều 40 về Kiểm kê tài sản) và Thông tư 200/2014/TT-BTC / Thông tư 133/2016/TT-BTC về xử lý chênh lệch kiểm kê.
- Chuẩn mực kiểm toán và kiểm soát nội bộ về phân tách trách nhiệm (Segregation of Duties): Người giữ kho không tự ý duyệt điều chỉnh số liệu chênh lệch.
- Thực hành tốt nhất (Best Practice) về Cycle Count theo phương pháp phân tầng ABC trong quản trị kho vận hiện đại.

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Sơ đồ vị trí kho (Bin/Location)** | Danh sách mã kệ, tầng, ô chứa hàng hoặc phân khu trưng bày tại cửa hàng. |
| **Dữ liệu phân loại ABC** | Danh sách SKU phân theo nhóm A, B, C để thiết lập tần suất đếm luân phiên phù hợp. |
| **Thiết bị kiểm kê** | Máy kiểm kho PDA, điện thoại cài app quét mã vạch hoặc phiếu kiểm kê giấy (nếu chưa có PDA). |
| **Nhân sự tham gia** | Phân công Tổ kiểm kê độc lập (kế toán/vận hành) và Thủ kho hướng dẫn vị trí. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Sơ đồ vị trí kho (Bin/Location)": "<Danh sách mã kệ, tầng, ô chứa hàng hoặc phân khu>",
  "Dữ liệu phân loại ABC": "<Danh sách SKU phân theo nhóm A, B, C để thiết lậ>",
  "Thiết bị kiểm kê": "<Máy kiểm kho PDA, điện thoại cài app quét mã vạc>",
  "Nhân sự tham gia": "<Phân công Tổ kiểm kê độc lập (kế toán/vận hành) >"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Lập lịch kiểm kê và chốt sổ cắt (Cut-off) giao dịch
  - Lên lịch Cycle Count hàng ngày/tuần: Nhóm A đếm 1 lần/tháng (hoặc tuần), Nhóm B đếm 1 lần/quý, Nhóm C đếm 1-2 lần/năm.
  - Thực hiện Cut-off trước giờ kiểm kê: Hoàn tất nhập xuất các phiếu dở dang, tách riêng hàng chờ giao đã đóng gói và hàng lỗi chờ trả NCC.

### Bước 2: Tổ chức đếm thực tế theo nguyên tắc đếm mù (Blind Count)
  - Xuất danh sách vị trí/SKU cần kiểm kê nhưng ẩn cột 'Số lượng tồn trên hệ thống' để tránh nhân viên đối phó điền số theo máy.
  - Quét mã vạch từng vị trí kệ (Bin-to-Bin) hoặc từng sản phẩm, đếm đủ số lượng nguyên thùng + lẻ và ghi nhận hạn sử dụng nếu có.

### Bước 3: Đối chiếu chênh lệch và kiểm đếm lại lần 2 (Recount)
  - Nhập số lượng thực đếm vào hệ thống để tự động so sánh với số sổ sách (Book Stock) và lọc ra các mã có độ lệch vượt ngưỡng cho phép.
  - Tổ chức đếm lại lần 2 bởi nhân sự khác đối với toàn bộ các mã bị lệch trước khi kết luận chênh lệch chính thức.

### Bước 4: Điều tra nguyên nhân gốc rễ (Root Cause Analysis)
  - Kiểm tra lịch sử thẻ kho (Stock Card): tìm lỗi nhập nhầm đơn vị tính (thùng/cái), xuất nhầm biến thể màu/size, chưa lên phiếu hoàn hàng hoặc mất cắp.
  - Kiểm tra các vị trí lân cận xem hàng có bị cất nhầm ô (Put-away error) hay không.

### Bước 5: Lập biên bản xử lý chênh lệch và điều chỉnh kho
  - Lập Biên bản kiểm kê hàng tồn kho có chữ ký của Tổ kiểm kê, Thủ kho và Kế toán/Quản lý phê duyệt.
  - Thực hiện bút toán điều chỉnh tăng/giảm kho trên phần mềm, quy trách nhiệm bồi thường (nếu vượt định mức hao hụt) và cập nhật chỉ số IRA.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Độ chính xác tồn kho (Inventory Record Accuracy - IRA): IRA (%) = (Số SKU hoặc Số vị trí khớp đúng trong ngưỡng dung sai / Tổng số SKU hoặc vị trí được kiểm) * 100%. Mục tiêu chuẩn >= 99.0%.
- Công thức tính số lượng mã cần Cycle Count mỗi ngày = (Số mã A * Tần suất A/năm + Số mã B * Tần suất B/năm + Số mã C * Tần suất C/năm) / Số ngày làm việc trong năm.
- Nguyên tắc Đếm mù (Blind Count): Phiếu đếm của nhân viên kiểm kho tuyệt đối không hiển thị số tồn hệ thống.

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Cho phép nhân viên vừa đếm vừa xem số tồn trên máy tính dẫn đến tình trạng 'đếm cho khớp sổ' mà không phát hiện mất hàng thực tế.
- [!] Không thực hiện Cut-off phiếu nhập xuất trước khi đếm khiến hàng đang di chuyển hoặc đã xuất hóa đơn bị đếm trùng hoặc đếm thiếu.
- [!] Tùy tiện điều chỉnh tăng/giảm tồn kho trên phần mềm mà không tìm nguyên nhân gốc rễ làm sai lệch giá vốn và báo cáo tài chính.

### Checklist đầu ra bắt buộc
- [ ] Quy trình SOP kiểm kê kho toàn phần và kiểm kê luân phiên (Cycle Count).
- [ ] Lịch phân bổ Cycle Count hàng ngày/tuần theo ma trận ABC cho cả năm.
- [ ] Mẫu Phiếu đếm mù (Blind Count Sheet) và Biên bản kiểm kê xử lý chênh lệch chuẩn kế toán.
- [ ] Bảng theo dõi chỉ số IRA (Inventory Record Accuracy) và phân tích nguyên nhân sai lệch.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/rtl-cycle-count-stocktake-sop.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\rtl-cycle-count-stocktake-sop` (Windows) hoặc `~/.gemini/config/plugins/rtl-cycle-count-stocktake-sop` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/rtl-cycle-count-stocktake-sop/` vào `.agents/skills/rtl-cycle-count-stocktake-sop` hoặc `.claude/skills/rtl-cycle-count-stocktake-sop`.

### Cấu trúc tệp trong Repository
```text
rtl-cycle-count-stocktake-sop/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/rtl-cycle-count-stocktake-sop/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).

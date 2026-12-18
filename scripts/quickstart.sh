#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="204"
SKILL_SLUG="rtl-cycle-count-stocktake-sop"
REPO_URL="https://github.com/vbc-official/rtl-cycle-count-stocktake-sop.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Sơ đồ vị trí kho (Bin/Location)" "Danh sách mã kệ, tầng, ô chứa hàng hoặc phân khu trưng bày tại cửa hàng."
  printf '  - %s: %s\n' "Dữ liệu phân loại ABC" "Danh sách SKU phân theo nhóm A, B, C để thiết lập tần suất đếm luân phiên phù hợp."
  printf '  - %s: %s\n' "Thiết bị kiểm kê" "Máy kiểm kho PDA, điện thoại cài app quét mã vạch hoặc phiếu kiểm kê giấy (nếu chưa có PDA)."
  printf '  - %s: %s\n' "Nhân sự tham gia" "Phân công Tổ kiểm kê độc lập (kế toán/vận hành) và Thủ kho hướng dẫn vị trí."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Quy trình SOP kiểm kê kho toàn phần và kiểm kê luân phiên (Cycle Count)."
  printf '%s\n' "2. [ ] Lịch phân bổ Cycle Count hàng ngày/tuần theo ma trận ABC cho cả năm."
  printf '%s\n' "3. [ ] Mẫu Phiếu đếm mù (Blind Count Sheet) và Biên bản kiểm kê xử lý chênh lệch chuẩn kế toán."
  printf '%s\n' "4. [ ] Bảng theo dõi chỉ số IRA (Inventory Record Accuracy) và phân tích nguyên nhân sai lệch."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Lập lịch kiểm kê và chốt sổ cắt (Cut-off) giao dịch"
  printf '   - %s\n' "Lên lịch Cycle Count hàng ngày/tuần: Nhóm A đếm 1 lần/tháng (hoặc tuần), Nhóm B đếm 1 lần/quý, Nhóm C đếm 1-2 lần/năm."
  printf '   - %s\n' "Thực hiện Cut-off trước giờ kiểm kê: Hoàn tất nhập xuất các phiếu dở dang, tách riêng hàng chờ giao đã đóng gói và hàng lỗi chờ trả NCC."
  printf '%s\n' "2. Tổ chức đếm thực tế theo nguyên tắc đếm mù (Blind Count)"
  printf '   - %s\n' "Xuất danh sách vị trí/SKU cần kiểm kê nhưng ẩn cột 'Số lượng tồn trên hệ thống' để tránh nhân viên đối phó điền số theo máy."
  printf '   - %s\n' "Quét mã vạch từng vị trí kệ (Bin-to-Bin) hoặc từng sản phẩm, đếm đủ số lượng nguyên thùng + lẻ và ghi nhận hạn sử dụng nếu có."
  printf '%s\n' "3. Đối chiếu chênh lệch và kiểm đếm lại lần 2 (Recount)"
  printf '   - %s\n' "Nhập số lượng thực đếm vào hệ thống để tự động so sánh với số sổ sách (Book Stock) và lọc ra các mã có độ lệch vượt ngưỡng cho phép."
  printf '   - %s\n' "Tổ chức đếm lại lần 2 bởi nhân sự khác đối với toàn bộ các mã bị lệch trước khi kết luận chênh lệch chính thức."
  printf '%s\n' "4. Điều tra nguyên nhân gốc rễ (Root Cause Analysis)"
  printf '   - %s\n' "Kiểm tra lịch sử thẻ kho (Stock Card): tìm lỗi nhập nhầm đơn vị tính (thùng/cái), xuất nhầm biến thể màu/size, chưa lên phiếu hoàn hàng hoặc mất cắp."
  printf '   - %s\n' "Kiểm tra các vị trí lân cận xem hàng có bị cất nhầm ô (Put-away error) hay không."
  printf '%s\n' "5. Lập biên bản xử lý chênh lệch và điều chỉnh kho"
  printf '   - %s\n' "Lập Biên bản kiểm kê hàng tồn kho có chữ ký của Tổ kiểm kê, Thủ kho và Kế toán/Quản lý phê duyệt."
  printf '   - %s\n' "Thực hiện bút toán điều chỉnh tăng/giảm kho trên phần mềm, quy trách nhiệm bồi thường (nếu vượt định mức hao hụt) và cập nhật chỉ số IRA."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Độ chính xác tồn kho (Inventory Record Accuracy - IRA): IRA (%) = (Số SKU hoặc Số vị trí khớp đúng trong ngưỡng dung sai / Tổng số SKU hoặc vị trí được kiểm) * 100%. Mục tiêu chuẩn >= 99.0%."
  printf '  * %s\n' "Công thức tính số lượng mã cần Cycle Count mỗi ngày = (Số mã A * Tần suất A/năm + Số mã B * Tần suất B/năm + Số mã C * Tần suất C/năm) / Số ngày làm việc trong năm."
  printf '  * %s\n' "Nguyên tắc Đếm mù (Blind Count): Phiếu đếm của nhân viên kiểm kho tuyệt đối không hiển thị số tồn hệ thống."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac

#!/usr/bin/env python3
"""Python runner and input validator for rtl-cycle-count-stocktake-sop."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "204",
  "slug": "rtl-cycle-count-stocktake-sop",
  "title": "Quy trình kiểm kê kho định kỳ và kiểm kê luân phiên (Cycle Count)",
  "description": "Xây dựng quy trình chuẩn (SOP) cho cả kiểm kê toàn phần định kỳ và kiểm kê luân phiên hàng ngày/tuần (Cycle Count) theo nhóm ABC, giúp duy trì độ chính xác tồn kho trên 99% mà không cần đóng cửa kho.",
  "category": "Bán lẻ, POS, Kho vận & Chuỗi cung ứng",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Sơ đồ vị trí kho (Bin/Location)",
      "detail": "Danh sách mã kệ, tầng, ô chứa hàng hoặc phân khu trưng bày tại cửa hàng."
    },
    {
      "field": "Dữ liệu phân loại ABC",
      "detail": "Danh sách SKU phân theo nhóm A, B, C để thiết lập tần suất đếm luân phiên phù hợp."
    },
    {
      "field": "Thiết bị kiểm kê",
      "detail": "Máy kiểm kho PDA, điện thoại cài app quét mã vạch hoặc phiếu kiểm kê giấy (nếu chưa có PDA)."
    },
    {
      "field": "Nhân sự tham gia",
      "detail": "Phân công Tổ kiểm kê độc lập (kế toán/vận hành) và Thủ kho hướng dẫn vị trí."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Lập lịch kiểm kê và chốt sổ cắt (Cut-off) giao dịch",
      "actions": [
        "Lên lịch Cycle Count hàng ngày/tuần: Nhóm A đếm 1 lần/tháng (hoặc tuần), Nhóm B đếm 1 lần/quý, Nhóm C đếm 1-2 lần/năm.",
        "Thực hiện Cut-off trước giờ kiểm kê: Hoàn tất nhập xuất các phiếu dở dang, tách riêng hàng chờ giao đã đóng gói và hàng lỗi chờ trả NCC."
      ]
    },
    {
      "stepTitle": "Tổ chức đếm thực tế theo nguyên tắc đếm mù (Blind Count)",
      "actions": [
        "Xuất danh sách vị trí/SKU cần kiểm kê nhưng ẩn cột 'Số lượng tồn trên hệ thống' để tránh nhân viên đối phó điền số theo máy.",
        "Quét mã vạch từng vị trí kệ (Bin-to-Bin) hoặc từng sản phẩm, đếm đủ số lượng nguyên thùng + lẻ và ghi nhận hạn sử dụng nếu có."
      ]
    },
    {
      "stepTitle": "Đối chiếu chênh lệch và kiểm đếm lại lần 2 (Recount)",
      "actions": [
        "Nhập số lượng thực đếm vào hệ thống để tự động so sánh với số sổ sách (Book Stock) và lọc ra các mã có độ lệch vượt ngưỡng cho phép.",
        "Tổ chức đếm lại lần 2 bởi nhân sự khác đối với toàn bộ các mã bị lệch trước khi kết luận chênh lệch chính thức."
      ]
    },
    {
      "stepTitle": "Điều tra nguyên nhân gốc rễ (Root Cause Analysis)",
      "actions": [
        "Kiểm tra lịch sử thẻ kho (Stock Card): tìm lỗi nhập nhầm đơn vị tính (thùng/cái), xuất nhầm biến thể màu/size, chưa lên phiếu hoàn hàng hoặc mất cắp.",
        "Kiểm tra các vị trí lân cận xem hàng có bị cất nhầm ô (Put-away error) hay không."
      ]
    },
    {
      "stepTitle": "Lập biên bản xử lý chênh lệch và điều chỉnh kho",
      "actions": [
        "Lập Biên bản kiểm kê hàng tồn kho có chữ ký của Tổ kiểm kê, Thủ kho và Kế toán/Quản lý phê duyệt.",
        "Thực hiện bút toán điều chỉnh tăng/giảm kho trên phần mềm, quy trách nhiệm bồi thường (nếu vượt định mức hao hụt) và cập nhật chỉ số IRA."
      ]
    }
  ],
  "rules": [
    "Độ chính xác tồn kho (Inventory Record Accuracy - IRA): IRA (%) = (Số SKU hoặc Số vị trí khớp đúng trong ngưỡng dung sai / Tổng số SKU hoặc vị trí được kiểm) * 100%. Mục tiêu chuẩn >= 99.0%.",
    "Công thức tính số lượng mã cần Cycle Count mỗi ngày = (Số mã A * Tần suất A/năm + Số mã B * Tần suất B/năm + Số mã C * Tần suất C/năm) / Số ngày làm việc trong năm.",
    "Nguyên tắc Đếm mù (Blind Count): Phiếu đếm của nhân viên kiểm kho tuyệt đối không hiển thị số tồn hệ thống."
  ],
  "pitfalls": [
    "Cho phép nhân viên vừa đếm vừa xem số tồn trên máy tính dẫn đến tình trạng 'đếm cho khớp sổ' mà không phát hiện mất hàng thực tế.",
    "Không thực hiện Cut-off phiếu nhập xuất trước khi đếm khiến hàng đang di chuyển hoặc đã xuất hóa đơn bị đếm trùng hoặc đếm thiếu.",
    "Tùy tiện điều chỉnh tăng/giảm tồn kho trên phần mềm mà không tìm nguyên nhân gốc rễ làm sai lệch giá vốn và báo cáo tài chính."
  ],
  "checklist": [
    "Quy trình SOP kiểm kê kho toàn phần và kiểm kê luân phiên (Cycle Count).",
    "Lịch phân bổ Cycle Count hàng ngày/tuần theo ma trận ABC cho cả năm.",
    "Mẫu Phiếu đếm mù (Blind Count Sheet) và Biên bản kiểm kê xử lý chênh lệch chuẩn kế toán.",
    "Bảng theo dõi chỉ số IRA (Inventory Record Accuracy) và phân tích nguyên nhân sai lệch."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())

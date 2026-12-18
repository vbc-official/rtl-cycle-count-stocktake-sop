#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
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
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };

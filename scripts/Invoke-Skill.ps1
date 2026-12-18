<#
.SYNOPSIS
PowerShell runner for standalone skill repository rtl-cycle-count-stocktake-sop.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/rtl-cycle-count-stocktake-sop'
)

$ErrorActionPreference = 'Stop'
$SkillId = '204'
$SkillSlug = 'rtl-cycle-count-stocktake-sop'
$RepoUrl = 'https://github.com/vbc-official/rtl-cycle-count-stocktake-sop.git'

$RequiredInputs = @(
    @{ Field = 'Sơ đồ vị trí kho (Bin/Location)'; Detail = 'Danh sách mã kệ, tầng, ô chứa hàng hoặc phân khu trưng bày tại cửa hàng.' },
    @{ Field = 'Dữ liệu phân loại ABC'; Detail = 'Danh sách SKU phân theo nhóm A, B, C để thiết lập tần suất đếm luân phiên phù hợp.' },
    @{ Field = 'Thiết bị kiểm kê'; Detail = 'Máy kiểm kho PDA, điện thoại cài app quét mã vạch hoặc phiếu kiểm kê giấy (nếu chưa có PDA).' },
    @{ Field = 'Nhân sự tham gia'; Detail = 'Phân công Tổ kiểm kê độc lập (kế toán/vận hành) và Thủ kho hướng dẫn vị trí.' }
)
$Checklist = @(
    'Quy trình SOP kiểm kê kho toàn phần và kiểm kê luân phiên (Cycle Count).',
    'Lịch phân bổ Cycle Count hàng ngày/tuần theo ma trận ABC cho cả năm.',
    'Mẫu Phiếu đếm mù (Blind Count Sheet) và Biên bản kiểm kê xử lý chênh lệch chuẩn kế toán.',
    'Bảng theo dõi chỉ số IRA (Inventory Record Accuracy) và phân tích nguyên nhân sai lệch.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Quy trình kiểm kê kho định kỳ và kiểm kê luân phiên (Cycle Count)'
            Category = 'Bán lẻ, POS, Kho vận & Chuỗi cung ứng'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}

# Review đặc tả và RTL cầu AHB-to-AXI4

**Ngày review** 2026-12-17 · **Kết luận** Chưa đạt cả hai bộ rule.

Review áp dụng cho đặc tả v0.2 và RTL đang có trong working tree, trên commit nền `b8a1ca338acdad9677c6bff2b55d5ea9d6985279`. So sánh với snapshot trước khi thêm cổng báo ngắt burst. Bộ rule dùng là bản đang cài trong `.agents/skills`. Hai bản `SKILL.md` và `rule.md` của mỗi skill trùng SHA-256 với bản tương ứng trong `.codex/skills`. Phạm vi “latest” trong báo cáo là bản cài tại thời điểm review.

| Nguồn | SHA-256 |
|---|---|
| Đặc tả v0.2 | `9a496f589b29f1664eb446e269ecbd9f05db6a5c4619c37d653a9583b61ea854` |
| `vlsit-asic-ip-microspec/rule.md` | `2adb6b39bc9354f8dc85d808d4459a047fe282b76ce1a1e51fb191c8917c08f2` |
| `vlsit-rtl-generator/rule.md` | `b28228d2a6b809fee2efe1c11f774d8ff8258681cfbdeeacbe5855755c2dd4fd` |
| RTL Design Rules v2 đi kèm generator | `21e2598fff3bf735b067355c766f4e322e188a24dacd3b4b95bb01c5d483ae9b` |

## 1. Phát hiện ưu tiên

| Mức độ | Phát hiện | Căn cứ và cách xác nhận |
|---|---|---|
| Cao · rủi ro chức năng | Có thể kẹt khi địa chỉ SEQ kế tiếp không hợp lệ trong burst ghi đang đệm. | Trong WR_CAPTURE, `w_input_err=1` giữ `w_req_ready=0`. Với một địa chỉ đang chọn bridge, logic AHB giữ `HREADYOUT=0`. Khi interconnect trả `HREADY` theo Subordinate đang giữ pha dữ liệu, lỗi tiếp theo không thể được nhận vào queue. Nhánh dừng do lỗi lại cần `HREADY=1`; nhánh đọc descriptor lỗi cũng không thể tiến vì địa chỉ đó chưa được nhận. Chuỗi điều kiện này có thể chặn cả việc xả phần burst đã nhận và phản hồi ERROR trên beat bị từ chối, trái với REQ-FUNC-009 và REQ-ERR-002. Đây là suy luận tĩnh. Log elaboration của bench trước đó có cảnh báo `UNOPTFLAT` cùng đường tín hiệu, nhưng chưa có mô phỏng kích đúng ca local rejection. Tái hiện bằng một INCR4 ghi đủ điều kiện, sau một beat đã nhận đặt beat SEQ sai căn chỉnh, giữ `i_ahb_burst_end=0` và kết nối hồi tiếp READY như interconnect thực. Kiểm cả AXI drain và ERROR hai chu kỳ trên beat bị từ chối. [Điều kiện dừng](../../rtl/m_ahb2axi_ctrl.sv#L431) · [Điều kiện nhận](../../rtl/m_ahb2axi_ctrl.sv#L580) · [HREADYOUT](../../rtl/m_ahb2axi_ahb_if.sv#L102) · [Log elaboration](../../sim/runs/rtl_burst_end_verilator_05/modified/elaboration.log#L33) |
| Cao · rule RTL | **51 lỗi COM-13/P37**. Một tín hiệu được gán trong nhiều câu lệnh chọn độc lập của cùng process. | 45 lỗi ở controller và 6 lỗi ở AHB adapter. Ví dụ `reg_burst_term_seen` được set khi dừng capture và clear khi phản hồi hoàn tất, với độ ưu tiên dựa vào thứ tự câu lệnh. Viết lại mỗi nhóm bằng một nhánh ưu tiên rõ ràng và giữ nguyên hành vi quan sát được, rồi chạy lại bench. Hai danh sách finding trùng nhau theo rule, tệp, tín hiệu và nội dung sau khi bỏ số dòng. [RTL hiện tại](rtl_current.md) · [Snapshot trước thay đổi](rtl_pre_change.md) · [Ví dụ AHB adapter](../../rtl/m_ahb2axi_ahb_if.sv#L118) |
| Cao · rule timing | Thiếu §13.1 và §13.2. Clock `CLK-CORE` vẫn TBD, chưa có giới hạn độ sâu logic. | Microspec R-079/R-080 và RTL generator R-104. Cần tần số mục tiêu, ngân sách độ sâu tổ hợp và input/output, cùng quyết định cho các đường tổ hợp sâu. Hai đường cần đưa vào đánh giá là chọn độ dài đoạn AXI trong cùng trang 4 KiB và từ tín hiệu báo ngắt đến HREADYOUT. [Đặc tả §13](../../spec/AHB2AXI_Bridge_Design_Specification.md#13-performance-power-and-area) · [Spec gaps](spec_gaps.log) |
| Trung bình · hợp đồng | Bảng HPROT còn nói burst đủ điều kiện “may aggregate”, trong khi REQ-FUNC-005 yêu cầu phải phát burst AXI tương ứng. | Đồng bộ §6.3 với REQ-FUNC-005 và DEC-BURST-001 để scoreboard có một kết quả chuẩn duy nhất. REQ-IF-001 cũng cần nêu rõ cổng báo ngắt riêng, vì hiện mới mô tả tập cổng cố định là clock, reset, AHB và AXI trong khi §6 liệt kê thêm IF-004. [Bảng HPROT](../../spec/AHB2AXI_Bridge_Design_Specification.md#hprot-mapping) · [Danh mục yêu cầu](../../spec/AHB2AXI_Bridge_Design_Specification.md#3-requirements-and-traceability) |
| Trung bình · tích hợp | Tên `i_ahb_burst_end` cần có quyết định đặt tên cho cổng custom. | §6.3 xác định đây là điều khiển riêng của bridge. RTL Design Rules NAM-10/PRT-01 dành tiền tố giao thức cho mnemonic chuẩn và có nhóm `i_ctrl_` cho điều khiển ở biên IP. Review đường tương thích trước khi quyết định giữ tên theo ngoại lệ được duyệt hoặc đặt tên theo nhóm điều khiển tại wrapper. [Cổng TOP](../../rtl/m_ahb2axi_top.sv#L29) |

## 2. Đặc tả theo vlsit-asic-ip-microspec

| Rule | Kết quả | Bằng chứng |
|---|---|---|
| R-013/R-015 | Kiểm tra cấu trúc nhận đủ 22 mục. Có ID yêu cầu và traceability; còn các sai lệch hợp đồng nêu trên. | [Spec checker](spec_check.log) · [§19](../../spec/AHB2AXI_Bridge_Design_Specification.md#19-requirement-to-verification-traceability) |
| R-018/R-057/R-085 | FAIL. Hình §5.2 có SVG và JSON nhưng thiếu nguồn `.drawio` cùng tên. | [Log](spec_check.log) · [§5.2](../../spec/AHB2AXI_Bridge_Design_Specification.md#52-block-diagram) |
| R-042/R-081–R-084 | FAIL. Chưa có cấu trúc `VLSIT_<DESIGN_FUNCTION>_HDS`, file TOP theo tên yêu cầu và cột Source/Module specification. Theo vai trò mô tả hiện tại, ba module bridge tự phát triển cần spec riêng gồm AHB adapter, controller và AXI adapter. FIFO tái sử dụng cần link tài liệu nguồn. Checker không chạy được phần module do thiếu hai cột. | [Module checker](spec_modules.log) · [§14.2](../../spec/AHB2AXI_Bridge_Design_Specification.md#142-rtl-hierarchy) |
| R-068–R-071 | Chưa đạt. §10.1 mô tả pha ở mức khái quát, thiếu bảng trạng thái, điều kiện chuyển/ưu tiên và hình FSM chỉnh sửa được cho controller. | [§10.1](../../spec/AHB2AXI_Bridge_Design_Specification.md#101-modes-and-state-transitions) · [State enum](../../rtl/m_ahb2axi_ctrl.sv#L103) |
| R-017/R-073/R-074 | Chưa đạt. §10.3 chưa có waveform đặc tả cho báo ngắt burst mới và ca lỗi liên quan. Hình không có fenced `json` và waveform không có fenced `wavedrom` đi kèm trong tài liệu. Checker label báo 7 chỗ tràn trên WF-002, WF-003 và WF-006. WF-001, WF-004 và WF-005 đạt kiểm tra kích thước label. | [§10.3](../../spec/AHB2AXI_Bridge_Design_Specification.md#103-cycle-level-behavior) · [Waveform checker](spec_waveform_checks.log) |
| R-079/R-080 | FAIL. Cả hai mục bắt buộc đều thiếu. | [Spec checker](spec_check.log) |
| R-078 | Một phần. Có độ rộng ID và dải cấu hình. Chưa mô tả rõ phép wrap giới hạn và cách triển khai bounded trong đặc tả. | [§8–9](../../spec/AHB2AXI_Bridge_Design_Specification.md#9-data-representation-and-arithmetic) |
| R-076/R-077 | Chưa đủ mục tài liệu. §11.2 ghi N/A chung vì không có CSR. Cần các mục applicability riêng và quy trình giao dịch thực tế của bridge. | [§11.2](../../spec/AHB2AXI_Bridge_Design_Specification.md#112-software-sequences) |
| Rule yêu cầu CSR/workbook | Không áp dụng. Bridge không có thanh ghi phần mềm. | [§11.1](../../spec/AHB2AXI_Bridge_Design_Specification.md#111-csr-specification-source) |

## 3. RTL theo vlsit-rtl-generator

| Rule | Kết quả | Bằng chứng |
|---|---|---|
| R-012 và COM-13/P37 | **FAIL**. 4 tệp bridge, 51 lỗi đều COM-13, 2 cảnh báo. Kết quả này độc lập với lint và ca kiểm tra chức năng. | [Checker hiện tại](rtl_current.md) · [Checker snapshot](rtl_pre_change.md) |
| HIE-02 | Cảnh báo trên controller là phát hiện heuristic. TOP thực `m_ahb2axi_top` chỉ có interconnect declarations và instance controller. Controller là module con, nên cảnh báo này không chứng minh TOP chứa logic. | [TOP RTL](../../rtl/m_ahb2axi_top.sv#L12) |
| PAR-03/P10 | Cảnh báo literal `110` trong nhánh decode HPROT. Đây là đuôi của encoding theo bảng §6.3. Có cơ sở xem xét dưới PAR-04 về encoding chuẩn. Chưa có disposition duyệt. | [Decode](../../rtl/m_ahb2axi_ctrl.sv#L315) |
| R-014 lint | Filelist gốc bị wrapper Python từ chối vì hiểu các dòng bắt đầu bằng `#` là source. Chạy lại với bản sao bỏ comment, giữ nguyên tám source và thứ tự. Verilator đạt 0 lỗi, có 30 cảnh báo. | [Lần gốc](verilator_summary.log) · [Kết quả lần chạy lại](verilator_normalized_summary.log) |
| R-013 disposition lint | 25 `PINCONNECTEMPTY` do năm nhóm output trạng thái FIFO nối rỗng có chủ đích; 5 `PINMISSING` do `o_rd_blk` không có named connection ở năm instance FIFO. Cần quyết định rõ chấp nhận tín hiệu bỏ dùng hoặc kết nối kiểu project yêu cầu. Chưa có waiver. | [Toàn bộ log lint](verilator_normalized.log) |
| R-101/R-104 | Parameter elaboration đã gọi nhưng script trả 3 vì tool Yosys được tìm thấy không có plugin slang. Chưa đo độ sâu hoặc kiểm closure theo clock target. | [Parameter elaboration](parameter_elab_normalized.log) · [Spec gaps](spec_gaps.log) |
| R-024/R-025/R-048/R-095–R-098/R-105 | Chưa đủ bằng chứng phát hành. Có tám ca scoped pass ở đợt thay đổi và vplan 52 obligation. Chưa thấy `dv_spec.md` duy nhất cho bộ kiểm chứng. Review không xác nhận bộ ca tích hợp tối thiểu, assertion-hit, fault detection và phê duyệt waveform theo từng ca. | [Kết quả 8 ca trước đó](../../sim/runs/rtl_burst_end_verilator_05/comparison.json) · [Vplan](../../sim/docs/00_plan/vplan.csv) |
| R-106 | Bug report cũ có 4 mục đang `Pending`. Kiểm tra yêu cầu engineer confirmation báo FAIL với 4 mục. | [Bug report trước đó](../../sim/docs/bug_report.md) · [Log kiểm tra](bug_confirmation_check.log) |

## 4. Phạm vi và cách kiểm lại

Lần review chạy các lệnh `vlsit_spec_tool.py check/modules`, `vlsit_waveform_svg.py check` trên sáu WaveJSON, `vlsit_spec_gaps.py gaps`, `vlsit_rtl_check.py check/coverage`, `vlsit_lint_rtl.py lint` và `vlsit_bug_report_check.py --require-confirmation`. Filelist chuẩn hóa dành riêng cho review nằm trong cùng thư mục. [Danh mục rule tự động và thủ công](rtl_checker_coverage.log) · [Filelist review](lint_normalized.f)

Phạm vi xác nhận có kiểm tra tự động, đọc nguồn và đối chiếu chứng cứ hiện có. Không chạy regression mới, proof hình thức, tổng hợp, phân tích timing (STA), kiểm tra hình ở mức phóng 100%, hoặc coverage toàn khối. Không thay đổi đặc tả, RTL hay quyết định trong bug report.

# AHB-to-AXI4 bridge simulation / Mô phỏng cầu nối AHB-to-AXI4

## Status / Trạng thái

Pre-G0 intake. See the [verification report](docs/verification_report.md) for scope, tool versions, open specification decisions and coverage status. The workspace is initialized. Build commands, a reviewed dependency export, resource limits, execution receipts and cold replay are pending.

Đang chuẩn bị trước G0. Xem [báo cáo kiểm chứng](docs/verification_report.md) để biết phạm vi, phiên bản công cụ, câu hỏi về đặc tả và trạng thái coverage. Workspace đã được khởi tạo. Lệnh build, danh sách dependency đã duyệt, giới hạn tài nguyên, biên nhận chạy và cold replay đang chờ.

## Layout and compatibility / Cấu trúc và tương thích

| Existing location / Vị trí cũ | Campaign location / Vị trí mới | Use / Mục đích |
|---|---|---|
| [Design specification](../spec/AHB2AXI_Bridge_Design_Specification.md) | [docs/00_plan](docs/00_plan) | Requirement inventory and review / Danh mục yêu cầu và hồ sơ duyệt |
| [Legacy verification](../verification) | env/, tb/, models/, tests/ | Reusable verification inputs, subject to review / Các đầu vào kiểm chứng được xem xét để tái sử dụng |
| ../rtl and the synchronous FIFO dependency | dut/, snapshots/ | Frozen compiler inputs with transitive dependency evidence / Đầu vào biên dịch đã cố định cùng bằng chứng dependency bắc cầu |
| [Legacy evidence](../verification/docs/legacy_evidencewaveform_compare.md) | runs/, coverage/ | New runs and measured coverage / Lần chạy mới và coverage đo được |

Legacy artifacts remain available at their original paths. Each campaign execution uses a new run directory. Retain raw outputs, failed runs, waveforms, coverage databases, exact arguments, tool versions, seeds, resource measurements and snapshots together.

Các hiện vật cũ vẫn được lưu tại đường dẫn gốc. Mỗi lần chạy dùng một thư mục riêng. Lưu cùng nhau kết quả thô, lần chạy lỗi, waveform, cơ sở dữ liệu coverage, tham số lệnh, phiên bản công cụ, seed, số liệu tài nguyên và snapshot.

## Prerequisites and replay / Điều kiện và chạy lại

The burst-end change has a separate directed before/after runner. From the bridge root, run `python sim/scripts/run_burst_end.py --tool-dir TOOL_BIN --verilator sim/runs/NEW_RUN_ID` using the installed native Verilator and C++ compiler directory. The [retained comparison](runs/rtl_burst_end_verilator_05/comparison.json) records the exact configuration used. The output path must be fresh.

Thay đổi burst-end có bộ chạy so sánh trước/sau riêng. Từ thư mục bridge, chạy lệnh trên với thư mục chứa Verilator và trình biên dịch C++ đã cài. Xem [hồ sơ so sánh](runs/rtl_burst_end_verilator_05/comparison.json) để biết cấu hình đã dùng. Dùng thư mục đầu ra mới.

Python 3.12.10 and the Verilator 5.053 development build were detected. The exact simulator and coverage collector versions are in the report. Future run configuration goes in env/replay_manifest.json, and dependency review goes in env/build_inputs.json. Use the project-approved tool installations. Document any environment requirements and external license provisioning in the manifest.

Đã tìm thấy Python 3.12.10 và bản phát triển Verilator 5.053. Chuỗi phiên bản đầy đủ của simulator và công cụ coverage nằm trong báo cáo. Cấu hình chạy sẽ nằm trong env/replay_manifest.json và hồ sơ duyệt dependency trong env/build_inputs.json. Dùng công cụ được dự án duyệt. Ghi yêu cầu biến môi trường và cách cấp giấy phép bên ngoài trong manifest.

After configuration and review, run the retained Python helper from this directory. Seal the reviewed inputs, check the package, execute a reference run and replay the same case, configuration and seed in a fresh directory. Record the scope and result comparison in the execution receipts. Commands below are templates until the first baseline and reference run exist.

Sau khi cấu hình và duyệt, chạy công cụ Python đã lưu từ thư mục này. Đóng gói đầu vào đã duyệt, kiểm tra gói, chạy tham chiếu và chạy lại cùng testcase, cấu hình và seed trong thư mục mới. Ghi phạm vi và kết quả đối chiếu trong biên nhận thực thi. Các lệnh sau là mẫu cho đến khi có baseline và lần chạy tham chiếu.

    python scripts/vlsit_sim_workspace.py seal --root .
    python scripts/vlsit_sim_workspace.py check --root .
    python scripts/vlsit_sim_workspace.py execute --root . --baseline BASELINE_ID --run-id original_001
    python scripts/vlsit_sim_workspace.py replay --root . --baseline BASELINE_ID --run-id replay_001 --reference-run original_001

The resource review will record RAM, disk, one-job starting concurrency and the waveform policy in env/resource_budget.json before the first run. When a run fails, preserve its log and outputs. Reproductions use a new run ID with the original seed and configuration.

Trước lần chạy đầu tiên, hồ sơ env/resource_budget.json sẽ ghi RAM, dung lượng đĩa, giới hạn ban đầu một job và chính sách waveform. Giữ log và kết quả khi chạy lỗi. Khi tái hiện, dùng mã lần chạy mới với seed và cấu hình gốc.

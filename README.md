# Custom RV32I Processor with APB Interface

RISC-V RV32I 명령어 37개를 처리하는 Multi-Cycle CPU를 SystemVerilog로 설계하고, AMBA APB 버스로 RAM과 GPIO를 연결해 Basys3 보드에서 C 코드를 실행한 프로젝트입니다.

- 기간: 2026.09 (반도체 설계 및 검증 교육, 4인 팀 프로젝트)
- 보드 / 툴: Basys3 (Artix-7), Vivado, SystemVerilog, UVM, VCS · Verdi
- 담당: APB 인터페이스 (`apb_requester.sv`, `apb_ram.sv`, `apb_gpo.sv`, `apb_gpi.sv`)
- 발표 자료: [docs/RV32I-APB-SoC_presentation.pdf](docs/RV32I-APB-SoC_presentation.pdf)

| 구조 | 보드 동작 (누적합 결과를 LED로 출력) |
|---|---|
| ![block diagram](docs/block_diagram.png) | ![board](docs/board.jpg) |

## 주요 내용

- Harvard 구조의 Multi-Cycle RV32I CPU (Fetch, Decode, Execute, Memory, Writeback)
- Single-Cycle 구조에서 Load 명령의 경로가 100MHz를 만족하지 못해 Multi-Cycle로 바꾸고, WNS 1.16ns의 타이밍 여유 확보
- AMBA APB Requester FSM (IDLE → SETUP → ACCESS)과 주소 디코딩으로 RAM, GPO, GPI 연결
- 1부터 10까지 더하는 C 코드를 실행해 결과(55)를 GPO를 통해 보드 LED로 출력
- UVM으로 R/I Type 명령어를 검증 (팀원 담당, 랜덤 명령어 300개 PASS, 커버리지 100%)

## 내가 맡은 부분: APB 인터페이스

- CPU의 MEM 단계에서 Store/Load 요청이 오면 Requester가 IDLE → SETUP → ACCESS로 전이하며 APB 전송을 수행
- 주소 상위 비트(PADDR[31:28])로 RAM과 Peripheral을 나누고, PADDR[11:8]로 Peripheral을 선택
- Completer의 PRDATA, PREADY를 다시 CPU로 돌려주는 MUX 구성
- 설계 전에 APB 신호와 주소 맵을 표로 정리해 팀과 먼저 맞춘 뒤 구현

## 주소 맵

<img src="docs/address_map.png" width="480">

| 주소 | 대상 |
|---|---|
| PADDR[31:28] = 0010 | Peripheral (PADDR[11:8]로 GPO, GPI 선택) |
| 그 외 | Data RAM |

## APB 전송 시뮬레이션

Store/Load 요청에 따라 PSEL, PENABLE, PREADY가 SETUP → ACCESS 순서로 움직이는 파형

![apb waveform](docs/apb_waveform.png)

## UVM 명령어 검증 (팀원 담당)

R/I Type 명령어를 랜덤으로 만들어 CPU에 넣고, 참조 모델과 레지스터 결과를 비교하는 UVM 환경입니다. 이 부분은 팀원이 맡았고, 코드는 이 저장소에 포함되어 있지 않습니다. 자세한 내용은 발표 자료 11~20쪽에 있습니다.

<img src="docs/uvm_architecture.png" width="600">

- sequence가 랜덤 명령어를 만들고, driver가 instruction ROM에 backdoor로 기록
- monitor가 레지스터 writeback을 샘플링해 scoreboard(참조 모델 비교)와 coverage로 전달
- 결과: PASS 300 / FAIL 0, 레지스터 비교 901건 불일치 0, 명령어 type × funct3 커버리지 100%

<img src="docs/uvm_result.png" width="600">

## 폴더

```
rtl/   CPU와 APB 설계 소스 (top: rv32i_top.sv), rom_code.mem은 실행할 프로그램
tb/    top 테스트벤치
docs/  구조도, 주소 맵, 파형, 보드 사진, UVM 검증 결과, 발표 자료(PDF)
```

## 실행

1. Vivado에서 `rtl/`의 파일을 추가하고 top을 `rv32i_top`으로 지정
2. `tb/tb_rv32i.sv`로 시뮬레이션하면 data memory에 누적합이 저장되는 과정을 확인할 수 있음
3. 보드에 올리면 GPO에 연결된 LED로 결과가 표시됨

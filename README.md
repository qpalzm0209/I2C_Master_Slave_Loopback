# I2C Master/Slave Loopback

## 프로젝트 개요

I2C Master와 Slave를 FPGA 내부에 함께 구성하고, SDA/SCL 기반 직렬 통신을 loopback 형태로 검증하는 프로젝트입니다.

## 목표 동작

- 버튼 입력 또는 내부 제어 신호를 기준으로 I2C Master가 전송을 시작합니다.
- Master는 SCL을 생성하고 SDA 라인을 통해 address/data를 전송합니다.
- I2C Slave는 start/stop 조건과 bit timing을 해석해 데이터를 수신합니다.
- 수신 결과는 FND 표시 모듈을 통해 보드에서 확인할 수 있습니다.

## 기술 스택

| 구분 | 내용 |
| --- | --- |
| 핵심 개념 | I2C, SDA/SCL open-drain style 제어, Master/Slave, start/stop condition, ACK/NACK |
| 사용 장비 | Basys3 FPGA, Button, 7-segment FND |
| 사용 언어 | SystemVerilog |
| 개발 도구 | Vivado, HDL simulation testbench |

## 시스템 구조

```text
i2c_top
├─ btn_debouncer
├─ i2c_master
├─ i2c_slave
└─ rx_fnd_controller
   └─ hex_to_7seg
```

- `i2c_top`: I2C Master/Slave와 보드 입출력, FND 표시를 연결하는 탑 모듈입니다.
- `btn_debouncer`: 버튼 입력의 채터링을 제거해 안정적인 trigger를 만듭니다.
- `i2c_master`: I2C 전송 시퀀스, SCL 생성, SDA 출력 제어를 담당합니다.
- `i2c_slave`: Master가 보낸 address/data를 수신하고 응답 흐름을 처리합니다.
- `rx_fnd_controller`: 수신 데이터를 FND에 표시할 segment/select 신호로 변환합니다.

## 검증 방식

- `i2c_loopback_tb`에서 Master가 보낸 데이터가 Slave를 통해 정상 수신되는지 확인할 수 있습니다.

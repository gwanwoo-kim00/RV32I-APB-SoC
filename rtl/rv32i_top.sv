`timescale 1ns/1ps

module rv32i_top(
    input  logic        clk,
    input  logic        rst,
    input  logic [ 7:0] sw,
    output logic [ 7:0] led
    );

    logic rst_n;
    assign rst_n = ~rst;

    logic [31:0] instr_code;
    logic [31:0] instr_addr;
    logic [31:0] bus_addr;
    logic [31:0] bus_wdata;
    logic [31:0] bus_rdata;
    logic        bus_we;
    logic [2:0]  itype;
    logic        ready;
    logic        transfer;

    logic        PREADY0;
    logic        PREADY1;
    logic        PREADY2;
    logic        PREADY3;
    logic        PREADY4;
    logic        PREADY5;
    logic        PREADY6;
    logic [31:0] PRDATA0;
    logic [31:0] PRDATA1;
    logic [31:0] PRDATA2;
    logic [31:0] PRDATA3;
    logic [31:0] PRDATA4;
    logic [31:0] PRDATA5;
    logic [31:0] PRDATA6;
    logic [31:0] PADDR;
    logic [31:0] PWDATA;
    logic        PWRITE;
    logic        PENABLE;
    logic        PSEL0;
    logic        PSEL1;
    logic        PSEL2;
    logic        PSEL3;
    logic        PSEL4;
    logic        PSEL5;
    logic        PSEL6;

    rv32i_cpu U0_RV32I_CPU(
        .*
        );

    instruction_rom U1_INSTRUCTION_ROM(
        .*
        );

    apb_ram U2_APB_RAM(
        .*,
        .PSEL   (PSEL0),
        .PREADY (PREADY0),
        .PRDATA (PRDATA0)
        );

    apb_requester U3_APB_REQUESTER(
        .*
        );

    apb_gpi U3_apb_gpi(
        .*,
        .PSEL   (PSEL1),
        .PREADY (PREADY1),
        .PRDATA (PRDATA1),
        .gpi_in (sw)
        );

    apb_gpo U4_apb_gpo(
        .*,
        .PSEL   (PSEL2),
        .PREADY (PREADY2),
        .PRDATA (PRDATA2),
        .gpo_out(led)
        );

endmodule

module rv32i_cpu(
    input  logic        clk,
    input  logic        rst_n,
    input  logic [31:0] instr_code,
    input  logic [31:0] bus_rdata,
    input  logic        ready,
    output logic [31:0] instr_addr,
    output logic [31:0] bus_addr,
    output logic [31:0] bus_wdata,
    output logic        bus_we,
    output logic [2:0]  itype,
    output logic        transfer
    );

    logic rf_we;
    logic [3:0] alu_control;
    logic alusrc_sel;
    logic [2:0] rf_srcsel;
    logic branch, jal, jalr, pc_en;

    datapath U0_DATAPATH(.*);

    control_unit U1_CONTROL_UNIT(.*);

endmodule

`timescale 1ns / 1ps

module apb_gpo(
    input  logic        clk,
    input  logic        rst_n,
    input  logic [31:0] PADDR,
    input  logic [31:0] PWDATA,
    input  logic        PWRITE,
    input  logic        PENABLE,
    input  logic        PSEL,
    output logic        PREADY,
    output logic [31:0] PRDATA,
    output logic [ 7:0] gpo_out
    );

    logic [31:0] output_register;
    logic [31:0] ctrl_register;

    assign gpo_out  = (ctrl_register) ? output_register[7:0] : 8'd0;
    assign PREADY   = (PENABLE&PSEL) ? 1'b1 : 1'b0;

    always_ff @(posedge clk)
    begin
        if(!rst_n)
        begin
            ctrl_register   <= 32'd0;
            output_register <= 32'd0;
        end
        else if(PWRITE && PENABLE && PSEL)
        begin
            case(PADDR[7:0])
                8'h00 : ctrl_register   <= PWDATA;
                8'h04 : output_register <= PWDATA;
                default : ;
            endcase
        end
    end

    always_comb
    begin
        PRDATA = 32'd0;
        if(PSEL && !PWRITE)
        begin
            case(PADDR[7:0])
                8'h00 : PRDATA = ctrl_register;
                8'h04 : PRDATA = output_register;
            endcase
        end
    end

endmodule

module data_memory(
    input  logic        clk,
    input  logic [31:0] daddr,
    input  logic [31:0] dwdata,
    input  logic        dwe,
    input  logic [2:0]  itype,
    output logic [31:0] drdata
);

    logic [31:0] dmem [0:127];
    logic [31:0] word_read;
    always_ff @(posedge clk)
    begin
        if(dwe)
        begin
            case(itype)
                3'b000 :
                    case(daddr[1:0])
                        2'b00 : dmem[daddr[31:2]][ 7: 0] <= dwdata[7:0];
                        2'b01 : dmem[daddr[31:2]][15: 8] <= dwdata[7:0];
                        2'b10 : dmem[daddr[31:2]][23:16] <= dwdata[7:0];
                        2'b11 : dmem[daddr[31:2]][31:24] <= dwdata[7:0];
                    endcase
                3'b001 :
                    case(daddr[1])
                        1'b0 : dmem[daddr[31:2]][15: 0] <= dwdata[15:0];
                        1'b1 : dmem[daddr[31:2]][31:16] <= dwdata[15:0];
                    endcase
                3'b010 :
                    dmem[daddr[31:2]] <= dwdata;

                default : dmem[daddr[31:2]] <= dmem[daddr[31:2]];
            endcase
        end
    end

    assign word_read = dmem[daddr[31:2]];

    always_comb
    begin
        case(itype)
            3'b000 :
                case(daddr[1:0])
                    2'b00 : drdata = {{24{word_read[7]}},  word_read[7:0]};
                    2'b01 : drdata = {{24{word_read[15]}}, word_read[15:8]};
                    2'b10 : drdata = {{24{word_read[23]}}, word_read[23:16]};
                    2'b11 : drdata = {{24{word_read[31]}}, word_read[31:24]};
                endcase
            3'b001 :
                case(daddr[1])
                    1'b0 : drdata = {{16{word_read[15]}}, word_read[15:0]};
                    1'b1 : drdata = {{16{word_read[31]}}, word_read[31:16]};
                endcase
            3'b010 :
                drdata = word_read;
            3'b100 :
                case(daddr[1:0])
                    2'b00 : drdata = {24'd0, word_read[7:0]};
                    2'b01 : drdata = {24'd0, word_read[15:8]};
                    2'b10 : drdata = {24'd0, word_read[23:16]};
                    2'b11 : drdata = {24'd0, word_read[31:24]};
                endcase
            3'b101 :
                case(daddr[1])
                    1'b0 : drdata = {16'd0, word_read[15:0]};
                    1'b1 : drdata = {16'd0, word_read[31:16]};
                endcase
        endcase
    end

endmodule

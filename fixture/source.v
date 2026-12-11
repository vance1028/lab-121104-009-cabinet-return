`timescale 1ns/1ps
module bench_source(
    input wire clk, input wire reset, input wire [6:0] drive,
    input wire [23:0] data,
    output wire [7:0] flags, output wire [15:0] reading
);

    reg [3:0] pulse_left;
    reg ret_level;
    reg [7:0] stamp;
    assign flags={3'b0,drive[3:1],pulse_left!=0,ret_level};
    assign reading={stamp,4'b0,pulse_left};
    always @(posedge clk) begin
        if(reset) begin pulse_left<=0; stamp<=0; ret_level<=0; end
        else if(drive[0]) begin
            pulse_left<=data[3:0]; ret_level<=data[4]; stamp<=data[15:8];
        end else if(pulse_left>1) pulse_left<=pulse_left-1'b1;
        else begin pulse_left<=0; ret_level<=0; end
    end

endmodule

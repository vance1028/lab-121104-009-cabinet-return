`timescale 1ns/1ps
module bench_source(input wire clk,reset,input wire [6:0] drive,input wire [23:0] data,
    output wire [7:0] flags,output wire [15:0] reading);
    reg [3:0] old_left,new_left;
    reg [2:0] old_tail,new_tail;
    reg [3:0] old_stamp,new_stamp;
    reg [1:0] aux_left;
    reg aux_done, calibration_input;
    reg [1:0] phase_delay;
    reg [1:0] reset_generation;
    wire old_drive=old_left!=0 || old_tail!=0;
    wire new_drive=new_left!=0 || new_tail!=0;
    wire old_signal=old_left!=0;
    wire new_signal=new_left!=0 && !new_left[0];
    assign flags={old_drive,new_drive,old_signal,new_signal,old_drive && new_drive,aux_left!=0,aux_done,drive[3]};
    assign reading={old_stamp,new_stamp,reset_generation,phase_delay,calibration_input,new_left[2:0]};
    always @(posedge clk) begin
        if(reset) begin old_left<=0; new_left<=0; old_tail<=0; new_tail<=0; old_stamp<=0; new_stamp<=0; aux_left<=0; aux_done<=0; calibration_input<=0; phase_delay<=0; reset_generation<=0; end
        else begin
            calibration_input<=drive[6];
            if(drive[6]) phase_delay<=data[15:14];
            aux_done<=0;
            if(drive[4]) aux_left<=2;
            else if(aux_left>1) aux_left<=aux_left-1'b1;
            else if(aux_left==1 && drive[5]) begin aux_left<=0; aux_done<=1; end
            if(drive[0]) begin old_left<=data[3:0]; old_tail<=data[10:8]; old_stamp<=data[19:16]; end
            else if(old_left!=0) old_left<=old_left-1'b1;
            else if(old_tail!=0) old_tail<=old_tail-1'b1;
            if(drive[1]) begin new_left<=data[7:4]; new_tail<=data[13:11]; new_stamp<=data[23:20]; end
            else if(new_left!=0) new_left<=new_left-1'b1;
            else if(new_tail!=0) new_tail<=new_tail-1'b1;
            if(drive[2]) begin new_left<=0; new_tail<=0; reset_generation<=reset_generation+1'b1; end
        end
    end
endmodule

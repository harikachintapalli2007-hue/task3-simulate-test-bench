`timescale 1ns/1ps

module tb_digital_controller;
    reg reset, enable, input_a, input_b;
    wire output_y;
    integer pass_count = 0;
    integer fail_count = 0;

    digital_controller dut (
        .reset(reset),
        .enable(enable),
        .input_a(input_a),
        .input_b(input_b),
        .output_y(output_y)
    );

    task check_case;
        input [8*24-1:0] case_name;
        input exp;
        begin
            #1;
            if (output_y === exp) begin
                $display("PASS: %0s expected=%b observed=%b", case_name, exp, output_y);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL: %0s expected=%b observed=%b", case_name, exp, output_y);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        $display("Digital Controller Task 3 - Self-checking testbench");

        // Normal case: all required conditions true and reset inactive.
        reset=0; enable=1; input_a=1; input_b=1;
        check_case("normal_all_enabled", 1'b1);

        // Reset priority: active-high reset forces output low.
        reset=1; enable=1; input_a=1; input_b=1;
        check_case("reset_priority", 1'b0);

        // Enable low blocks the output.
        reset=0; enable=0; input_a=1; input_b=1;
        check_case("enable_low", 1'b0);

        // One data input low blocks the output.
        reset=0; enable=1; input_a=0; input_b=1;
        check_case("input_a_low", 1'b0);

        // Missing/unknown input: output should be unknown in 4-state simulation.
        reset=0; enable=1; input_a=1'bx; input_b=1;
        #1;
        if (output_y === 1'bx) begin
            $display("PASS: unknown_input expected=x observed=%b", output_y);
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: unknown_input expected=x observed=%b", output_y);
            fail_count = fail_count + 1;
        end

        // Invalid logic level represented by Z; output should not be accepted as a valid 0/1.
        reset=0; enable=1; input_a=1; input_b=1'bz;
        #1;
        if (output_y === 1'bz || output_y === 1'bx) begin
            $display("PASS: invalid_z_input expected=x_or_z observed=%b", output_y);
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: invalid_z_input expected=x_or_z observed=%b", output_y);
            fail_count = fail_count + 1;
        end

        $display("SUMMARY: PASS=%0d FAIL=%0d", pass_count, fail_count);
        if (fail_count == 0) $display("RESULT: ALL TESTS PASSED");
        else $display("RESULT: TESTS FAILED");
        $finish;
    end
endmodule

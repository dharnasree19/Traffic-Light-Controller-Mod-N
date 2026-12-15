verilog
// Module 1: Parameterized Mod-N Counter
module mod_n_counter #(
    parameter WIDTH = 8
)(
    input  wire             clk,
    input  wire             rst_n,
    input  wire             enable,
    input  wire [WIDTH-1:0] mod_n,
    output reg  [WIDTH-1:0] count,
    output wire             timer_done
);

    assign timer_done = (count == (mod_n - 1'b1));

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count <= {WIDTH{1'b0}};
        end else if (enable) begin
            if (timer_done)
                count <= {WIDTH{1'b0}};
            else
                count <= count + 1'b1;
        end
    end

endmodule

// Module 2: Traffic-Light Controller Top Module (Moore FSM)
module traffic_light_controller (
    input  wire       clk,          // 1 Hz system tick
    input  wire       rst_n,        // Active-low async reset
    output reg  [2:0] main_light,   // {Red, Yellow, Green}
    output reg  [2:0] side_light    // {Red, Yellow, Green}
);

    localparam [2:0] S0_MAIN_GREEN  = 3'b000,
                     S1_MAIN_YELLOW = 3'b001,
                     S2_ALL_RED_1   = 3'b010,
                     S3_SIDE_GREEN  = 3'b011,
                     S4_SIDE_YELLOW = 3'b100,
                     S5_ALL_RED_2   = 3'b101;

    localparam [7:0] T_GREEN  = 8'd10,
                     T_YELLOW = 8'd3,
                     T_RED    = 8'd2;

    reg  [2:0] current_state, next_state;
    reg  [7:0] current_mod_n;
    wire [7:0] count_val;
    wire       timer_done;

    mod_n_counter #(.WIDTH(8)) u_timer (
        .clk        (clk),
        .rst_n      (rst_n),
        .enable     (1'b1),
        .mod_n      (current_mod_n),
        .count      (count_val),
        .timer_done (timer_done)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            current_state <= S2_ALL_RED_1;
        else if (timer_done)
            current_state <= next_state;
    end

    always @(*) begin
        case (current_state)
            S0_MAIN_GREEN:  begin next_state = S1_MAIN_YELLOW; current_mod_n = T_GREEN;  end
            S1_MAIN_YELLOW: begin next_state = S2_ALL_RED_1;   current_mod_n = T_YELLOW; end
            S2_ALL_RED_1:   begin next_state = S3_SIDE_GREEN;  current_mod_n = T_RED;    end
            S3_SIDE_GREEN:  begin next_state = S4_SIDE_YELLOW; current_mod_n = T_GREEN;  end
            S4_SIDE_YELLOW: begin next_state = S5_ALL_RED_2;   current_mod_n = T_YELLOW; end
            S5_ALL_RED_2:   begin next_state = S0_MAIN_GREEN;  current_mod_n = T_RED;    end
            default:        begin next_state = S2_ALL_RED_1;   current_mod_n = T_RED;    end
        endcase
    end

    always @(*) begin
        case (current_state)
            S0_MAIN_GREEN:  {main_light, side_light} = {3'b001, 3'b100};
            S1_MAIN_YELLOW: {main_light, side_light} = {3'b010, 3'b100};
            S2_ALL_RED_1:   {main_light, side_light} = {3'b100, 3'b100};
            S3_SIDE_GREEN:  {main_light, side_light} = {3'b100, 3'b001};
            S4_SIDE_YELLOW: {main_light, side_light} = {3'b100, 3'b010};
            S5_ALL_RED_2:   {main_light, side_light} = {3'b100, 3'b100};
            default:        {main_light, side_light} = {3'b100, 3'b100};
        endcase
    end

endmodule

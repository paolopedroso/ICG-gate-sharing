module \$_DFFE_PP_ (input D, C, R, E, output Q);
    wire gated_clk;
    
    sky130_fd_sc_hd__dlclkp_1 _TECHMAP_REPLACE_.icg_en (
        .GCLK(gated_clk), 
        .GATE(E),
        .CLK(C)
    );
    
    \$_DFF_P_ _TECHMAP_REPLACE_.gated_dff
        (.D(D), .C(gated_clk), .Q(Q));
endmodule

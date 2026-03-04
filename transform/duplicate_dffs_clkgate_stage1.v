module _TECHMAP_DFF_P_ (input D, C, output Q);
    $_DFF_P_ _TECHMAP_REPLACE_ (.D(D), .C(C), .Q(Q));
endmodule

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

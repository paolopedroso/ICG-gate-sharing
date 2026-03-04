module $_DFF_P_ (input D, C, output Q);
    wire connector;
    
    $_DFF_P_ _TECHMAP_REPLACE_.custom_FF_replace_1 
        (.D(D), .C(C), .Q(connector));
    
    $_DFF_P_ _TECHMAP_REPLACE_.custom_gated_FF_2 
        (.D(connector), .C(C), .Q(Q));
endmodule

module _TECHMAP_DLCLKP (input CLK, GATE, output GCLK);
    sky130_fd_sc_hd__dlclkp_1 _TECHMAP_REPLACE_ (
        .CLK(CLK), 
        .GATE(GATE), 
        .GCLK(GCLK)
    );
endmodule

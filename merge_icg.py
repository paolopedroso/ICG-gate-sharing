import json
import sys
import os
from collections import defaultdict

def merge_icg(design):
    top = os.environ["DESIGN_NAME"]
    icg_name = "sky130_fd_sc_hd__dlclkp_1"
    icg_gate_input_name = "GATE"
    icg_gate_output_name = "GCLK"
    icg_subname = "icg_en"
    dff_clk_input_name = "C"
    dff_subname = "gated_dff"

    # we first find all icg cells and map it to their cell and connection
    num_icg_cluster = 2

    icg_group = defaultdict(list)
    dff_group = defaultdict(list)

    for cell_k, cell_v in design["modules"][top]["cells"].items():

        if cell_v["type"] == str(icg_name) and str(icg_subname) in cell_k:

            # after techmap there should be only one connection
            if len(cell_v["connections"][str(icg_gate_input_name)]) > 1:
                sys.exit("This shouldn't happen")

            if len(cell_v["connections"][str(icg_gate_output_name)]) > 1:
                sys.exit("This shouldn't happen")

            # mapped like { cell_k : [ input, output ] }
            icg_group[cell_k].append(cell_v["connections"][str(icg_gate_input_name)][0]) 
            icg_group[cell_k].append(cell_v["connections"][str(icg_gate_output_name)][0])

        if str(dff_subname) in cell_k:
            
            if len(cell_v["connections"][str(dff_clk_input_name)]) > 1:
                sys.exit("This shouldn't happen")

            dff_group[cell_k].append(cell_v["connections"][str(dff_clk_input_name)][0]) 

    # we pick our cells we want to keep
    icg_keepers = defaultdict(list)
    keeper_count = defaultdict(int)

    for icg_name, signals in icg_group.items():
        input_signal = signals[0]
        output_signal = signals[1]
        
        # we keep icg by the number of clusters we want per input
        if keeper_count[input_signal] < num_icg_cluster:
            icg_keepers[icg_name] = [input_signal, output_signal]
            keeper_count[input_signal] += 1

    # regroup keepers by input signal for rewiring
    keepers_by_input = defaultdict(list)
    for keeper_icg, keeper_signals in icg_keepers.items():
        input_signal = keeper_signals[0]
        keepers_by_input[input_signal].append((keeper_icg, keeper_signals))

    # rewire gates
    for input_signal, keepers in keepers_by_input.items():
        keeper_names = {keeper_icg for keeper_icg, _ in keepers}
        
        # collect all victims except keepers
        victims = []
        for victim_icg, victim_signals in icg_group.items():
            if victim_signals[0] == input_signal and victim_icg not in keeper_names:
                victims.append(victim_icg)
        
        # use first keeper
        keeper_icg, keeper_signals = keepers[0]
        keeper_output = keeper_signals[1]
        
        # rewire all victims to this keeper
        for victim_icg_name in victims:
            victim_old_output = icg_group[victim_icg_name][1]
            
            # rewire DFFs to keeper output
            for dff, signal in dff_group.items():
                if signal[0] == victim_old_output:
                    dff_group[dff][0] = keeper_output
                    design["modules"][str(top)]["cells"][dff]["connections"][dff_clk_input_name] = [keeper_output]
            
            # disconnect wire rely on yosys clean optimizations
            design["modules"][str(top)]["cells"][victim_icg_name]["connections"][icg_gate_input_name] = []
            design["modules"][str(top)]["cells"][victim_icg_name]["connections"]["CLK"] = []
            design["modules"][str(top)]["cells"][victim_icg_name]["connections"][icg_gate_output_name] = []
            icg_group[victim_icg_name] = [None, None]

    print(f"\n{'/'*30} Results {'/'*30}\n")
    print(f"{'icg':<35}  input  output\n{"="*50}")
    for icg, signals in icg_group.items():
        print(f"{icg:<40} {', '.join(map(str, signals))}")

    print()

    print(f"{'dff':<35}     input\n{"="*50}")
    for dff, signals in dff_group.items():
        print(f"{dff:<40} {', '.join(map(str, signals))}")

    # write back to json
    # with open("demo_icg_merge.json", "w") as f:
    #     json.dump(design, f, indent=1)

if __name__ == "__main__":
    with open(sys.argv[1]) as f:
        design = json.load(f)
        merge_icg(design)
    
    with open(sys.argv[1], "w") as f:
        json.dump(design, f, indent=1)
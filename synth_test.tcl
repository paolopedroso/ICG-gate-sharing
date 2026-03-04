# this file is taken from OpenROAD-flow-scripts/flow/scripts/synth.tcl
yosys -import

source transform/connect_clk.tcl
source transform/merge_icg.tcl

exec sh -c "rm -f schematics/*.dot"

set design_name $::env(DESIGN_NAME)
set platform $::env(PLATFORM_LIB)

read_verilog -sv v/${design_name}.v
hierarchy -check -top ${design_name}

yosys cd $design_name
yosys rename clk clk_1
yosys cd
add -input clk_2 1 ${design_name}

synth -run :fine
keep_hierarchy
synth -flatten -run coarse:fine

renames -wire

opt -purge
simplemap
techmap -max_iter 1 -map transform/duplicate_dffs_clkgate_stage1.v

puts "Before merge"
show -notitle -stretch -format dot -prefix schematics/${design_name}_before_icg_merge
exec dot -Tpng schematics/${design_name}_before_icg_merge.dot -o schematics/${design_name}_before_icg_merge.png

write_json json/temp.json
exec -- python3 merge_icg.py json/temp.json
delete ${design_name}
read_json json/temp.json
opt_clean -purge

show -notitle -stretch -format dot -prefix schematics/${design_name}_after_icg_merge
exec dot -Tpng schematics/${design_name}_after_icg_merge.dot -o schematics/${design_name}_after_icg_merge.png

puts "After merge"
simplemap
techmap -max_iter 1 -map transform/duplicate_dffs_clkgate_stage2.v

opt -noff
flatten
clean -purge

connect_clk *custom_FF_replace_2 C clk_2
connect_clk *icg_en CLK clk_2
connect_clk *custom_FF_replace_1 C clk_1

techmap -autoproc -map transform/dff2latch.v
opt

setundef -zero

write_verilog -noattr -noexpr outputs/synth_output.v

show -notitle -stretch -format dot -prefix schematics/${design_name}_final
exec dot -Tpng schematics/${design_name}_final.dot -o schematics/${design_name}_final.png

exec sh -c "rm -f schematics/*.dot"
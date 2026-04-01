# wrapper script

proc merge_icg { design_name } {
    file mkdir /json
    write_json /json/orfs_netlist.json
    exec -- python3 /orfs_setup/merge_icg.py /json/orfs_netlist.json
    
    design -reset
    read_json /json/orfs_netlist.json
    opt_clean -purge
}
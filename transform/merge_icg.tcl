# wrapper script

proc merge_icg { design_name } { 
    write_json json/temp.json
    exec -- python3 merge_icg.py json/temp.json
    delete ${design_name}
    read_json json/temp.json
    opt_clean -purge
}

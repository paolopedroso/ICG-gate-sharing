#!/bin/bash

TAG="${1:-openroad/orfs:latest}"

echo "Running OpenROAD flow with tag: ${TAG}"

mkdir -p \
    "$(pwd)/outputs/results" \
    "$(pwd)/outputs/logs" \
    "$(pwd)/outputs/reports" \
    "$(pwd)/outputs/objects"

docker run --rm -it \
    -u "$(id -u)":"$(id -g)" \
    -v "$(pwd)/OpenROAD-flow-scripts/flow/scripts/synth.tcl:/OpenROAD-flow-scripts/flow/scripts/synth.tcl" \
    -v "$(pwd)/designs:/OpenROAD-flow-scripts/flow/designs" \
    -v "$(pwd)/orfs_setup:/orfs_setup" \
    -v "$(pwd)/json:/json" \
    -v "$(pwd)/outputs/results:/OpenROAD-flow-scripts/flow/results" \
    -v "$(pwd)/outputs/logs:/OpenROAD-flow-scripts/flow/logs" \
    -v "$(pwd)/outputs/reports:/OpenROAD-flow-scripts/flow/reports" \
    -v "$(pwd)/outputs/objects:/OpenROAD-flow-scripts/flow/objects" \
    -w /OpenROAD-flow-scripts \
    -e DISPLAY="${DISPLAY}" \
    -v /tmp/.X11-unix:/tmp/.X11-unix \
    -v "${HOME}/.Xauthority:/.Xauthority" \
    --network host \
    --security-opt seccomp=unconfined \
    "${TAG}"
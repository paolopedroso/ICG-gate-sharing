# Gate Sharing

Go through `demo.ipynb` for better understanding of this project.

## Introduction

This small project introduces gate sharing among ICG cells with optional ICG cell clustering.

Motivation: opt_merge and opt_share cannot preform merging on library cells.

## Synthesis

`demo.ipynb` and `synth_test.tcl` has been tailored for a custom two-phase clocked system using yosys `techmap` command.

## Demo

### Before Merge

![Before ICG Cell Merge](docs/before_merge.png)

### After Merge with Cluster = 1

![After ICG Cell Merge](docs/after_merge.png)

### After Merge with Cluster = 2

![After ICG Cell Merge Clustered](docs/dual_cluster.png)

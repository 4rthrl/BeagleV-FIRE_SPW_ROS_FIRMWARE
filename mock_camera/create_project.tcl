# SPDX-License-Identifier: Apache-2.0
# Reconstruct the mock-camera Libero project from exported source.
# This script only writes into build/mock_camera/libero.

set script_dir  [file dirname [file normalize [info script]]]
set repo_root   [file dirname $script_dir]

set build_root      [file join $repo_root build mock_camera]
set project_dir     [file join $build_root libero]
set export_dir      [file join $script_dir export_raw]
set constraints_dir [file join $script_dir constraints]
set mss_cxz         [file join $build_root MSS PF_SOC_MSS.cxz]

set project_name "BVF_GATEWARE_025T"
set top_level_name "DEFAULT_7CFE21AE5790E8F36A9F43"

puts "============================================================"
puts "Reconstructing mock-camera Libero project"
puts "Project directory: $project_dir"
puts "MSS component:     $mss_cxz"
puts "Export directory:  $export_dir"
puts "============================================================"

if {![file exists $mss_cxz]} {
    error "Missing generated MSS component: $mss_cxz"
}

if {![file exists [file join $export_dir "${top_level_name}_recursive.tcl"]]} {
    error "Missing recursive Libero export"
}

#
# Create fresh PolarFire SoC project
#
new_project \
    -location $project_dir \
    -name $project_name \
    -project_description {} \
    -block_mode 0 \
    -standalone_peripheral_initialization 0 \
    -instantiate_in_smartdesign 1 \
    -ondemand_build_dh 1 \
    -use_relative_path 0 \
    -linked_files_root_dir_env {} \
    -hdl {VERILOG} \
    -family {PolarFireSoC} \
    -die {MPFS025T} \
    -package {FCVG484} \
    -speed {STD} \
    -die_voltage {1.0} \
    -part_range {EXT} \
    -adv_options {IO_DEFT_STD:LVCMOS 1.8V} \
    -adv_options {RESTRICTPROBEPINS:0} \
    -adv_options {RESTRICTSPIPINS:0} \
    -adv_options {SYSTEM_CONTROLLER_SUSPEND_MODE:0} \
    -adv_options {TARGETDEVICESFORMIGRATION:MPFS095T;MPFS160T;MPFS095TL;MPFS160TL;} \
    -adv_options {TEMPR:EXT} \
    -adv_options {VCCI_1.2_VOLTR:EXT} \
    -adv_options {VCCI_1.5_VOLTR:EXT} \
    -adv_options {VCCI_1.8_VOLTR:EXT} \
    -adv_options {VCCI_2.5_VOLTR:EXT} \
    -adv_options {VCCI_3.3_VOLTR:EXT} \
    -adv_options {VOLTR:EXT}

#
# Match the working project's VHDL language mode.
#
project_settings -vhdl_mode {VHDL_2008}

smartdesign -memory_map_drc_change_error_to_warning 1

#
# Import exact source constraints captured from the working project.
#
import_files \
    -convert_EDN_to_HDL 0 \
    -io_pdc [file join $constraints_dir io base_design.pdc] \
    -fp_pdc [file join $constraints_dir fp NW_PLL.pdc] \
    -sdc    [file join $constraints_dir fic_clocks.sdc] \
    -fp_pdc [file join $constraints_dir fp SYZYGY.pdc] \
    -fp_pdc [file join $constraints_dir fp user.pdc] \
    -io_pdc [file join $constraints_dir io cape.pdc] \
    -io_pdc [file join $constraints_dir io M2.pdc] \
    -io_pdc [file join $constraints_dir io MIPI_CSI_INTERFACE.pdc] \
    -io_pdc [file join $constraints_dir io SYZYGY.pdc] \
    -io_pdc [file join $constraints_dir io user.pdc]

#
# Recursive export expects PF_SOC_MSS to exist already.
#
puts "Importing PF_SOC_MSS..."
import_mss_component -file $mss_cxz

#
# Recreate HDL cores and SmartDesign hierarchy.
# The exported scripts use relative paths, so execute them from export_raw.
#
puts "Reconstructing exported hierarchy..."

set old_pwd [pwd]
cd $export_dir

source "${top_level_name}_recursive.tcl"

cd $old_pwd

#
# Establish implementation root.
#
build_design_hierarchy
set_root -module "${top_level_name}::work"

#
# Associate source constraints with the implementation flow.
#
organize_tool_files \
    -tool {SYNTHESIZE} \
    -file [file join $project_dir constraint fic_clocks.sdc] \
    -module "${top_level_name}::work" \
    -input_type {constraint}

organize_tool_files \
    -tool {PLACEROUTE} \
    -file [file join $project_dir constraint io base_design.pdc] \
    -file [file join $project_dir constraint fp NW_PLL.pdc] \
    -file [file join $project_dir constraint fp SYZYGY.pdc] \
    -file [file join $project_dir constraint fp user.pdc] \
    -file [file join $project_dir constraint fic_clocks.sdc] \
    -file [file join $project_dir constraint io cape.pdc] \
    -file [file join $project_dir constraint io M2.pdc] \
    -file [file join $project_dir constraint io MIPI_CSI_INTERFACE.pdc] \
    -file [file join $project_dir constraint io SYZYGY.pdc] \
    -file [file join $project_dir constraint io user.pdc] \
    -module "${top_level_name}::work" \
    -input_type {constraint}

organize_tool_files \
    -tool {VERIFYTIMING} \
    -file [file join $project_dir constraint fic_clocks.sdc] \
    -module "${top_level_name}::work" \
    -input_type {constraint}

#
# Recreate Libero-derived timing constraints.
#
build_design_hierarchy
derive_constraints_sdc

puts ""
puts "============================================================"
puts "PROJECT RECONSTRUCTION COMPLETE"
puts "No synthesis or place-and-route was run."
puts "Project: [file join $project_dir "${project_name}.prjx"]"
puts "============================================================"

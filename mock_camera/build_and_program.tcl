# SPDX-License-Identifier: Apache-2.0
# Build and program an already reconstructed mock-camera Libero project.
#
# Required environment variable:
#   BUILD_VERSION=<integer>

set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file dirname $script_dir]

if {![info exists ::env(BUILD_VERSION)]} {
    error "BUILD_VERSION environment variable is not set"
}

set build_version $::env(BUILD_VERSION)

set build_root   [file join $repo_root build mock_camera]
set project_file [file join $build_root libero BVF_GATEWARE_025T.prjx]

set hss_image [
    file join $script_dir hss hss-envm-wrapper-bm1-p0.hex
]

set spiflash_cfg [
    file join $script_dir programming spiflash.cfg
]

set output_dir [
    file join $build_root bitstream LinuxProgramming
]

set silicon_signature "bea913b0"

if {![file exists $project_file]} {
    error "Libero project not found: $project_file"
}

if {![file exists $hss_image]} {
    error "HSS image not found: $hss_image"
}

if {![file exists $spiflash_cfg]} {
    error "SPI flash configuration not found: $spiflash_cfg"
}

file mkdir $output_dir

puts "============================================================"
puts "Opening reconstructed project"
puts "Version: $build_version"
puts "============================================================"

open_project -file $project_file

puts ""
puts "============================================================"
puts "Configuring programming options"
puts "============================================================"

configure_tool \
    -name {CONFIGURE_PROG_OPTIONS} \
    -params {back_level_version:0} \
    -params "design_version:$build_version" \
    -params "silicon_signature:$silicon_signature"

puts ""
puts "============================================================"
puts "SYNTHESIS"
puts "============================================================"

run_tool -name {SYNTHESIZE}

puts ""
puts "============================================================"
puts "PLACE AND ROUTE"
puts "============================================================"

run_tool -name {PLACEROUTE}

puts ""
puts "============================================================"
puts "VERIFY TIMING"
puts "============================================================"

run_tool -name {VERIFYTIMING}

puts ""
puts "============================================================"
puts "ADDING BOOT MODE 1 HSS eNVM CLIENT"
puts "============================================================"

set envm_cfg [file join $build_root envm_bm1.cfg]
set envm_file [open $envm_cfg w]

puts $envm_file "set_plain_text_client \\"
puts $envm_file "-client_name {BOOT_MODE_1_ENVM_CLIENT} \\"
puts $envm_file "-number_of_bytes 117248 \\"
puts $envm_file "-content_type {MEMORY_FILE} \\"
puts $envm_file "-content_file_format {Intel-Hex} \\"
puts $envm_file "-content_file {$hss_image} \\"
puts $envm_file "-mem_file_base_address {0x20220000} \\"
puts $envm_file "-start_page 0 \\"
puts $envm_file "-use_for_simulation 0 \\"
puts $envm_file "-reprogram 1 \\"
puts $envm_file "-use_as_rom 0 \\"
puts $envm_file "-fabric_access_read 1 \\"
puts $envm_file "-fabric_access_write 0 \\"
puts $envm_file "-mss_access_read 1 \\"
puts $envm_file "-mss_access_write 0"

close $envm_file

run_tool -name {GENERATEPROGRAMMINGDATA}

configure_envm -cfg_file $envm_cfg
configure_spiflash -cfg_file $spiflash_cfg

puts ""
puts "============================================================"
puts "GENERATING PROGRAMMING FILE"
puts "============================================================"

run_tool -name {GENERATEPROGRAMMINGFILE}

puts ""
puts "============================================================"
puts "EXPORTING mpfs_bitstream.spi"
puts "============================================================"

export_bitstream_file \
    -file_name {mpfs_bitstream} \
    -export_dir $output_dir \
    -format {SPI} \
    -for_ihp 0 \
    -limit_SVF_file_size 0 \
    -limit_SVF_file_by_max_filesize_or_vectors {} \
    -svf_max_filesize {} \
    -svf_max_vectors {} \
    -master_file 0 \
    -master_file_components {} \
    -encrypted_uek1_file 0 \
    -encrypted_uek1_file_components {} \
    -encrypted_uek2_file 0 \
    -encrypted_uek2_file_components {} \
    -trusted_facility_file 1 \
    -trusted_facility_file_components {FABRIC SNVM ENVM} \
    -zeroization_likenew_action 0 \
    -zeroization_unrecoverable_action 0 \
    -master_backlevel_bypass 0 \
    -uek1_backlevel_bypass 0 \
    -uek2_backlevel_bypass 0 \
    -master_include_plaintext_passkey 0 \
    -uek1_include_plaintext_passkey 0 \
    -uek2_include_plaintext_passkey 0 \
    -sanitize_snvm 0 \
    -sanitize_envm 0 \
    -trusted_facility_keep_fabric_operational 0 \
    -trusted_facility_skip_startup_seq 0 \
    -uek1_keep_fabric_operational 0 \
    -uek1_skip_startup_seq 0 \
    -uek1_high_water_mark {} \
    -uek2_keep_fabric_operational 0 \
    -uek2_skip_startup_seq 0 \
    -uek2_high_water_mark {}

save_project

puts ""
puts "============================================================"
puts "LIBERO BUILD AND BITSTREAM EXPORT COMPLETE"
puts "Version: $build_version"
puts "Output:  $output_dir/mpfs_bitstream.spi"
puts "============================================================"

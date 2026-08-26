set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file dirname $script_dir]

set project_file [file join \
    $repo_root build mock_camera libero BVF_GATEWARE_025T.prjx]

if {![file exists $project_file]} {
    error "Reconstructed Libero project not found: $project_file"
}

puts "============================================================"
puts "Opening reconstructed mock-camera project"
puts "Project: $project_file"
puts "============================================================"

open_project -file $project_file

puts ""
puts "============================================================"
puts "Running VERIFYTIMING"
puts "============================================================"

run_tool -name {VERIFYTIMING}

puts ""
puts "============================================================"
puts "TIMING VERIFICATION COMPLETE"
puts "============================================================"

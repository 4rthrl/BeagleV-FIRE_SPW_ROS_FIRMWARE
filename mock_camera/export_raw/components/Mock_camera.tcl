# Creating SmartDesign "Mock_camera"
set sd_name {Mock_camera}
create_smartdesign -sd_name ${sd_name}

# Disable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 0

# Create top level Scalar Ports
sd_create_scalar_port -sd_name ${sd_name} -port_name {clk_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {reset_n_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {spw_rxflag_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {spw_rxvalid_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {spw_txrdy_i} -port_direction {IN}

sd_create_scalar_port -sd_name ${sd_name} -port_name {spw_rxread_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {spw_txflag_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {spw_txwrite_o} -port_direction {OUT}


# Create top level Bus Ports
sd_create_bus_port -sd_name ${sd_name} -port_name {spw_rxdata_i} -port_direction {IN} -port_range {[7:0]}

sd_create_bus_port -sd_name ${sd_name} -port_name {spw_txdata_o} -port_direction {OUT} -port_range {[7:0]}


# Add camera_command_handler_0 instance
sd_instantiate_hdl_core -sd_name ${sd_name} -hdl_core_name {camera_command_handler} -instance_name {camera_command_handler_0}



# Add camera_frame_controller_0 instance
sd_instantiate_hdl_core -sd_name ${sd_name} -hdl_core_name {camera_frame_controller} -instance_name {camera_frame_controller_0}
# Exporting Parameters of instance camera_frame_controller_0
sd_configure_core_instance -sd_name ${sd_name} -instance_name {camera_frame_controller_0} -params {\
"G_HORIZONTAL_PIXELS:64" \
"G_VERTICAL_LINES:64" }\
-validate_rules 0
sd_save_core_instance_config -sd_name ${sd_name} -instance_name {camera_frame_controller_0}
sd_update_instance -sd_name ${sd_name} -instance_name {camera_frame_controller_0}



# Add camera_housekeeping_tx_0 instance
sd_instantiate_hdl_core -sd_name ${sd_name} -hdl_core_name {camera_housekeeping_tx} -instance_name {camera_housekeeping_tx_0}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {camera_housekeeping_tx_0:busy_o}



# Add camera_register_bank_0 instance
sd_instantiate_hdl_module -sd_name ${sd_name} -hdl_module_name {camera_register_bank} -hdl_file {hdl/camera_register_bank.vhd} -instance_name {camera_register_bank_0}



# Add camera_spw_tx_0 instance
sd_instantiate_hdl_core -sd_name ${sd_name} -hdl_core_name {camera_spw_tx} -instance_name {camera_spw_tx_0}
# Exporting Parameters of instance camera_spw_tx_0
sd_configure_core_instance -sd_name ${sd_name} -instance_name {camera_spw_tx_0} -params {\
"G_HORIZONTAL_PIXELS:64" \
"G_VERTICAL_LINES:64" }\
-validate_rules 0
sd_save_core_instance_config -sd_name ${sd_name} -instance_name {camera_spw_tx_0}
sd_update_instance -sd_name ${sd_name} -instance_name {camera_spw_tx_0}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {camera_spw_tx_0:frame_done_o}



# Add camera_spw_tx_arbiter_0 instance
sd_instantiate_hdl_core -sd_name ${sd_name} -hdl_core_name {camera_spw_tx_arbiter} -instance_name {camera_spw_tx_arbiter_0}



# Add Test_Pattern_Generator_C0_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {Test_Pattern_Generator_C0} -instance_name {Test_Pattern_Generator_C0_0}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {Test_Pattern_Generator_C0_0:FRAME_END_O}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {Test_Pattern_Generator_C0_0:LINE_END_O}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {Test_Pattern_Generator_C0_0:BAYER_O}



# Add scalar net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"Test_Pattern_Generator_C0_0:DATA_EN_I" "camera_frame_controller_0:data_en_o" "camera_spw_tx_0:line_generate_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"Test_Pattern_Generator_C0_0:DATA_VALID_O" "camera_spw_tx_0:pixel_valid_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"Test_Pattern_Generator_C0_0:FRAME_END_I" "camera_frame_controller_0:frame_end_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"Test_Pattern_Generator_C0_0:RESET_N_I" "camera_command_handler_0:reset_n_i" "camera_frame_controller_0:reset_n_i" "camera_housekeeping_tx_0:reset_n_i" "camera_register_bank_0:reset_n_i" "camera_spw_tx_0:reset_n_i" "camera_spw_tx_arbiter_0:reset_n_i" "reset_n_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"Test_Pattern_Generator_C0_0:SYS_CLK_I" "camera_command_handler_0:clk_i" "camera_frame_controller_0:clk_i" "camera_housekeeping_tx_0:clk_i" "camera_register_bank_0:clk_i" "camera_spw_tx_0:clk_i" "camera_spw_tx_arbiter_0:clk_i" "clk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_command_handler_0:abort_frame_o" "camera_frame_controller_0:abort_frame_i" "camera_register_bank_0:abort_frame_i" "camera_spw_tx_0:abort_frame_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_command_handler_0:cmd_error_o" "camera_register_bank_0:cmd_error_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_command_handler_0:cmd_valid_o" "camera_register_bank_0:cmd_valid_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_command_handler_0:housekeeping_request_o" "camera_housekeeping_tx_0:request_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_command_handler_0:spw_rxflag_i" "spw_rxflag_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_command_handler_0:spw_rxread_o" "spw_rxread_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_command_handler_0:spw_rxvalid_i" "spw_rxvalid_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_command_handler_0:start_frame_o" "camera_frame_controller_0:start_frame_i" "camera_register_bank_0:start_frame_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_frame_controller_0:frame_active_o" "camera_register_bank_0:frame_active_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_frame_controller_0:line_ready_i" "camera_spw_tx_0:line_ready_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_housekeeping_tx_0:done_o" "camera_spw_tx_arbiter_0:hk_done_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_housekeeping_tx_0:pending_o" "camera_spw_tx_arbiter_0:hk_pending_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_housekeeping_tx_0:spw_txflag_o" "camera_spw_tx_arbiter_0:hk_txflag_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_housekeeping_tx_0:spw_txrdy_i" "camera_spw_tx_arbiter_0:hk_txrdy_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_housekeeping_tx_0:spw_txwrite_o" "camera_spw_tx_arbiter_0:hk_txwrite_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_housekeeping_tx_0:tx_grant_i" "camera_spw_tx_arbiter_0:hk_grant_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_spw_tx_0:busy_o" "camera_spw_tx_arbiter_0:image_busy_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_spw_tx_0:spw_txflag_o" "camera_spw_tx_arbiter_0:image_txflag_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_spw_tx_0:spw_txrdy_i" "camera_spw_tx_arbiter_0:image_txrdy_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_spw_tx_0:spw_txwrite_o" "camera_spw_tx_arbiter_0:image_txwrite_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_spw_tx_arbiter_0:spw_txflag_o" "spw_txflag_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_spw_tx_arbiter_0:spw_txrdy_i" "spw_txrdy_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_spw_tx_arbiter_0:spw_txwrite_o" "spw_txwrite_o" }

# Add bus net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"Test_Pattern_Generator_C0_0:BAYER_PATTERN_I" "camera_command_handler_0:bayer_pattern_o" "camera_register_bank_0:bayer_pattern_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"Test_Pattern_Generator_C0_0:BLUE_O" "camera_spw_tx_0:pixel_blue_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"Test_Pattern_Generator_C0_0:GREEN_O" "camera_spw_tx_0:pixel_green_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"Test_Pattern_Generator_C0_0:PATTERN_SEL_I" "camera_command_handler_0:pattern_sel_o" "camera_register_bank_0:pattern_sel_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"Test_Pattern_Generator_C0_0:RED_O" "camera_spw_tx_0:pixel_red_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_command_handler_0:spw_rxdata_i" "spw_rxdata_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_housekeeping_tx_0:read_address_o" "camera_register_bank_0:read_address_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_housekeeping_tx_0:read_data_i" "camera_register_bank_0:read_data_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_housekeeping_tx_0:spw_txdata_o" "camera_spw_tx_arbiter_0:hk_txdata_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_spw_tx_0:spw_txdata_o" "camera_spw_tx_arbiter_0:image_txdata_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"camera_spw_tx_arbiter_0:spw_txdata_o" "spw_txdata_o" }


# Re-enable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 1
# Save the SmartDesign 
save_smartdesign -sd_name ${sd_name}
# Generate SmartDesign "Mock_camera"
generate_component -component_name ${sd_name}

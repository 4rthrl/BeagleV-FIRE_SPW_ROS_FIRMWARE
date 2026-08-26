# Creating SmartDesign "SPACEWIRE_INTERFACE"
set sd_name {SPACEWIRE_INTERFACE}
create_smartdesign -sd_name ${sd_name}

# Disable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 0

# Create top level Scalar Ports
sd_create_scalar_port -sd_name ${sd_name} -port_name {PRESETN} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {clk_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {rx_read_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {spw_data_in_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {spw_strobe_in_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {tx_flag_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {tx_write_i} -port_direction {IN}

sd_create_scalar_port -sd_name ${sd_name} -port_name {rx_flag_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {rx_valid_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {spw_data_out_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {spw_strobe_out_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {tx_ready_o} -port_direction {OUT}


# Create top level Bus Ports
sd_create_bus_port -sd_name ${sd_name} -port_name {tx_data_i} -port_direction {IN} -port_range {[7:0]}

sd_create_bus_port -sd_name ${sd_name} -port_name {rx_data_o} -port_direction {OUT} -port_range {[7:0]}


# Add INV_0 instance
sd_instantiate_macro -sd_name ${sd_name} -macro_name {INV} -instance_name {INV_0}



# Add spacewire_light_wrapper_0 instance
sd_instantiate_hdl_core -sd_name ${sd_name} -hdl_core_name {spacewire_light_wrapper} -instance_name {spacewire_light_wrapper_0}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {spacewire_light_wrapper_0:autostart_i} -value {VCC}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {spacewire_light_wrapper_0:linkstart_i} -value {GND}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {spacewire_light_wrapper_0:linkdisable_i} -value {GND}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {spacewire_light_wrapper_0:tx_half_full_o}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {spacewire_light_wrapper_0:rx_half_full_o}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {spacewire_light_wrapper_0:started_o}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {spacewire_light_wrapper_0:connecting_o}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {spacewire_light_wrapper_0:running_o}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {spacewire_light_wrapper_0:err_disconnect_o}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {spacewire_light_wrapper_0:err_parity_o}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {spacewire_light_wrapper_0:err_escape_o}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {spacewire_light_wrapper_0:err_credit_o}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {spacewire_light_wrapper_0:txdivcnt_i} -value {00000100}



# Add scalar net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"INV_0:A" "PRESETN" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"INV_0:Y" "spacewire_light_wrapper_0:rst_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"clk_i" "spacewire_light_wrapper_0:clk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"rx_flag_o" "spacewire_light_wrapper_0:rx_flag_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"rx_read_i" "spacewire_light_wrapper_0:rx_read_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"rx_valid_o" "spacewire_light_wrapper_0:rx_valid_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_light_wrapper_0:spw_data_in_i" "spw_data_in_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_light_wrapper_0:spw_data_out_o" "spw_data_out_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_light_wrapper_0:spw_strobe_in_i" "spw_strobe_in_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_light_wrapper_0:spw_strobe_out_o" "spw_strobe_out_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_light_wrapper_0:tx_flag_i" "tx_flag_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_light_wrapper_0:tx_ready_o" "tx_ready_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_light_wrapper_0:tx_write_i" "tx_write_i" }

# Add bus net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"rx_data_o" "spacewire_light_wrapper_0:rx_data_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_light_wrapper_0:tx_data_i" "tx_data_i" }


# Re-enable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 1
# Save the SmartDesign 
save_smartdesign -sd_name ${sd_name}
# Generate SmartDesign "SPACEWIRE_INTERFACE"
generate_component -component_name ${sd_name}

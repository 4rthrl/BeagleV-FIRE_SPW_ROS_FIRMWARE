# Creating SmartDesign "SPACEWIRE_INTERFACE"
set sd_name {SPACEWIRE_INTERFACE}
create_smartdesign -sd_name ${sd_name}

# Disable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 0

# Create top level Scalar Ports
sd_create_scalar_port -sd_name ${sd_name} -port_name {APBslave_PENABLE} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {APBslave_PSEL} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {APBslave_PWRITE} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {M_AXIS_m_axis_tready_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {PRESETN} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {clk_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {spw_data_in_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {spw_strobe_in_i} -port_direction {IN}

sd_create_scalar_port -sd_name ${sd_name} -port_name {APBslave_PREADY} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {APBslave_PSLVERR} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {M_AXIS_m_axis_tlast_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {M_AXIS_m_axis_tvalid_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dma_recovery_req_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {spw_data_out_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {spw_strobe_out_o} -port_direction {OUT}


# Create top level Bus Ports
sd_create_bus_port -sd_name ${sd_name} -port_name {APBslave_PADDR} -port_direction {IN} -port_range {[31:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {APBslave_PWDATA} -port_direction {IN} -port_range {[31:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {gpio_enable_i} -port_direction {IN} -port_range {[27:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {gpio_out_i} -port_direction {IN} -port_range {[27:0]}

sd_create_bus_port -sd_name ${sd_name} -port_name {APBslave_PRDATA} -port_direction {OUT} -port_range {[31:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {M_AXIS_m_axis_tdata_o} -port_direction {OUT} -port_range {[31:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {M_AXIS_m_axis_tdest_o} -port_direction {OUT} -port_range {[1:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {M_AXIS_m_axis_tid_o} -port_direction {OUT} -port_range {[2:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {M_AXIS_m_axis_tkeep_o} -port_direction {OUT} -port_range {[3:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {M_AXIS_m_axis_tstrb_o} -port_direction {OUT} -port_range {[3:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {modified_gpio_enable_o} -port_direction {OUT} -port_range {[27:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {modified_gpio_o} -port_direction {OUT} -port_range {[27:0]}


# Create top level Bus interface Ports
sd_create_bif_port -sd_name ${sd_name} -port_name {M_AXIS} -port_bif_vlnv {AMBA:AMBA4:AXI4Stream:r0p0_1} -port_bif_role {master} -port_bif_mapping {\
"TVALID:M_AXIS_m_axis_tvalid_o" \
"TREADY:M_AXIS_m_axis_tready_i" \
"TDATA:M_AXIS_m_axis_tdata_o" \
"TSTRB:M_AXIS_m_axis_tstrb_o" \
"TKEEP:M_AXIS_m_axis_tkeep_o" \
"TLAST:M_AXIS_m_axis_tlast_o" \
"TID:M_AXIS_m_axis_tid_o" \
"TDEST:M_AXIS_m_axis_tdest_o" } 

sd_create_bif_port -sd_name ${sd_name} -port_name {APBslave} -port_bif_vlnv {AMBA:AMBA2:APB:r0p0} -port_bif_role {slave} -port_bif_mapping {\
"PADDR:APBslave_PADDR" \
"PSELx:APBslave_PSEL" \
"PENABLE:APBslave_PENABLE" \
"PWRITE:APBslave_PWRITE" \
"PRDATA:APBslave_PRDATA" \
"PWDATA:APBslave_PWDATA" \
"PREADY:APBslave_PREADY" \
"PSLVERR:APBslave_PSLVERR" } 

# Add INV_0 instance
sd_instantiate_macro -sd_name ${sd_name} -macro_name {INV} -instance_name {INV_0}



# Add spacewire_apb_wrapper_0 instance
sd_instantiate_hdl_core -sd_name ${sd_name} -hdl_core_name {spacewire_apb_wrapper} -instance_name {spacewire_apb_wrapper_0}



# Add spacewire_axis_rx_bridge_0 instance
sd_instantiate_hdl_core -sd_name ${sd_name} -hdl_core_name {spacewire_axis_rx_bridge} -instance_name {spacewire_axis_rx_bridge_0}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {spacewire_axis_rx_bridge_0:packet_eop_o}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {spacewire_axis_rx_bridge_0:packet_eep_o}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {spacewire_axis_rx_bridge_0:invalid_control_o}



# Add spacewire_debug_monitor_0 instance
sd_instantiate_hdl_core -sd_name ${sd_name} -hdl_core_name {spacewire_debug_monitor} -instance_name {spacewire_debug_monitor_0}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {spacewire_debug_monitor_0:dbg_err_credit_i} -value {GND}



# Add spacewire_light_wrapper_0 instance
sd_instantiate_hdl_core -sd_name ${sd_name} -hdl_core_name {spacewire_light_wrapper} -instance_name {spacewire_light_wrapper_0}



# Add scalar net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"INV_0:A" "PRESETN" "spacewire_apb_wrapper_0:PRESETN" "spacewire_axis_rx_bridge_0:resetn_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"INV_0:Y" "spacewire_debug_monitor_0:rst_i" "spacewire_light_wrapper_0:rst_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"clk_i" "spacewire_apb_wrapper_0:PCLK" "spacewire_axis_rx_bridge_0:clk_i" "spacewire_debug_monitor_0:clk_i" "spacewire_light_wrapper_0:clk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dma_recovery_req_o" "spacewire_apb_wrapper_0:dma_recovery_req_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:debug_clear_o" "spacewire_debug_monitor_0:debug_clear_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_autostart_o" "spacewire_light_wrapper_0:autostart_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_connecting_i" "spacewire_light_wrapper_0:connecting_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_err_credit_i" "spacewire_light_wrapper_0:err_credit_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_err_disconnect_i" "spacewire_light_wrapper_0:err_disconnect_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_err_escape_i" "spacewire_light_wrapper_0:err_escape_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_err_parity_i" "spacewire_light_wrapper_0:err_parity_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_linkdisable_o" "spacewire_light_wrapper_0:linkdisable_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_linkstart_o" "spacewire_light_wrapper_0:linkstart_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_running_i" "spacewire_light_wrapper_0:running_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_rx_flag_i" "spacewire_axis_rx_bridge_0:spw_rx_flag_i" "spacewire_light_wrapper_0:rx_flag_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_rx_half_full_i" "spacewire_light_wrapper_0:rx_half_full_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_rx_valid_i" "spacewire_axis_rx_bridge_0:spw_rx_valid_i" "spacewire_light_wrapper_0:rx_valid_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_started_i" "spacewire_light_wrapper_0:started_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_tx_flag_o" "spacewire_light_wrapper_0:tx_flag_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_tx_half_full_i" "spacewire_light_wrapper_0:tx_half_full_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_tx_ready_i" "spacewire_light_wrapper_0:tx_ready_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_tx_write_o" "spacewire_light_wrapper_0:tx_write_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_axis_rx_bridge_0:spw_rx_read_o" "spacewire_light_wrapper_0:rx_read_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:dbg_credit_fct_i" "spacewire_light_wrapper_0:dbg_credit_fct_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:dbg_credit_nchar_i" "spacewire_light_wrapper_0:dbg_credit_nchar_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:dbg_errdisc_raw_i" "spacewire_light_wrapper_0:dbg_errdisc_raw_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:dbg_erresc_raw_i" "spacewire_light_wrapper_0:dbg_erresc_raw_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:dbg_errpar_raw_i" "spacewire_light_wrapper_0:dbg_errpar_raw_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:dbg_fctack_i" "spacewire_light_wrapper_0:dbg_fctack_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:dbg_gotbit_i" "spacewire_light_wrapper_0:dbg_gotbit_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:dbg_gotfct_i" "spacewire_light_wrapper_0:dbg_gotfct_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:dbg_gotnull_i" "spacewire_light_wrapper_0:dbg_gotnull_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:dbg_rxchar_i" "spacewire_light_wrapper_0:dbg_rxchar_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:dbg_rxflag_i" "spacewire_light_wrapper_0:dbg_rxflag_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:dbg_txack_i" "spacewire_light_wrapper_0:dbg_txack_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:dbg_xmit_fct_in_i" "spacewire_light_wrapper_0:dbg_xmit_fct_in_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:spw_data_in_i" "spacewire_light_wrapper_0:spw_data_in_i" "spw_data_in_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:spw_strobe_in_i" "spacewire_light_wrapper_0:spw_strobe_in_i" "spw_strobe_in_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_light_wrapper_0:spw_data_out_o" "spw_data_out_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_light_wrapper_0:spw_strobe_out_o" "spw_strobe_out_o" }

# Add bus net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"gpio_enable_i" "spacewire_apb_wrapper_0:gpio_enable_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"gpio_out_i" "spacewire_apb_wrapper_0:gpio_out_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"modified_gpio_enable_o" "spacewire_apb_wrapper_0:modified_gpio_enable_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"modified_gpio_o" "spacewire_apb_wrapper_0:modified_gpio_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:debug_data_edges_i" "spacewire_debug_monitor_0:debug_data_edges_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:debug_events_i" "spacewire_debug_monitor_0:debug_events_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:debug_live_i" "spacewire_debug_monitor_0:debug_live_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:debug_snapshot_aux_i" "spacewire_debug_monitor_0:debug_snapshot_aux_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:debug_snapshot_i" "spacewire_debug_monitor_0:debug_snapshot_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:debug_strobe_edges_i" "spacewire_debug_monitor_0:debug_strobe_edges_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_rx_data_i" "spacewire_axis_rx_bridge_0:spw_rx_data_i" "spacewire_light_wrapper_0:rx_data_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_tx_data_o" "spacewire_light_wrapper_0:tx_data_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_apb_wrapper_0:spw_txdivcnt_o" "spacewire_light_wrapper_0:txdivcnt_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:dbg_rx_credit_i" "spacewire_light_wrapper_0:dbg_rx_credit_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:dbg_rxdata_i" "spacewire_light_wrapper_0:dbg_rxdata_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:dbg_rxroom_i" "spacewire_light_wrapper_0:dbg_rxroom_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:dbg_state_i" "spacewire_light_wrapper_0:dbg_state_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"spacewire_debug_monitor_0:dbg_tx_credit_i" "spacewire_light_wrapper_0:dbg_tx_credit_o" }

# Add bus interface net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"APBslave" "spacewire_apb_wrapper_0:APBslave" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"M_AXIS" "spacewire_axis_rx_bridge_0:M_AXIS" }

# Re-enable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 1
# Save the SmartDesign 
save_smartdesign -sd_name ${sd_name}
# Generate SmartDesign "SPACEWIRE_INTERFACE"
generate_component -component_name ${sd_name}

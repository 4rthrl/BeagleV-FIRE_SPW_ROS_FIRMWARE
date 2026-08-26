# Exporting core spacewire_axis_rx_bridge to TCL
# Exporting Create HDL core command for module spacewire_axis_rx_bridge
create_hdl_core -file {hdl/spacewire_axis_rx_bridge.vhd} -module {spacewire_axis_rx_bridge} -library {work} -package {}
# Exporting BIF information of  HDL core command for module spacewire_axis_rx_bridge
hdl_core_add_bif -hdl_core_name {spacewire_axis_rx_bridge} -bif_definition {AXI4Stream:AMBA:AMBA4:master} -bif_name {M_AXIS} -signal_map {\
"TVALID:m_axis_tvalid_o" \
"TREADY:m_axis_tready_i" \
"TDATA:m_axis_tdata_o" \
"TSTRB:m_axis_tstrb_o" \
"TKEEP:m_axis_tkeep_o" \
"TLAST:m_axis_tlast_o" \
"TID:m_axis_tid_o" \
"TDEST:m_axis_tdest_o" }

# Exporting core spacewire_apb_wrapper to TCL
# Exporting Create HDL core command for module spacewire_apb_wrapper
create_hdl_core -file {hdl/spacewire_apb_wrapper.vhd} -module {spacewire_apb_wrapper} -library {work} -package {}
# Exporting BIF information of  HDL core command for module spacewire_apb_wrapper
hdl_core_add_bif -hdl_core_name {spacewire_apb_wrapper} -bif_definition {APB:AMBA:AMBA2:slave} -bif_name {APBslave} -signal_map {\
"PADDR:APBslave_PADDR" \
"PSELx:APBslave_PSEL" \
"PENABLE:APBslave_PENABLE" \
"PWRITE:APBslave_PWRITE" \
"PRDATA:APBslave_PRDATA" \
"PWDATA:APBslave_PWDATA" \
"PREADY:APBslave_PREADY" \
"PSLVERR:APBslave_PSLVERR" }

#Importing and Linking all the HDL source files used in the design
import_files -library work -hdl_source hdl/apb_arbiter.v
import_files -library work -hdl_source hdl/AXI4_address_shim.v
import_files -library work -hdl_source hdl/spacewire_vhd_pkg.vhd
import_files -library work -hdl_source hdl/spacewire_apb_wrapper.vhd
import_files -library work -hdl_source hdl/spacewire_axis_rx_bridge.vhd
import_files -library work -hdl_source hdl/spacewire_debug_monitor.vhd
import_files -library work -hdl_source hdl/spwpkg.vhd
import_files -library work -hdl_source hdl/spwlink.vhd
import_files -library work -hdl_source hdl/spwram.vhd
import_files -library work -hdl_source hdl/spwrecv.vhd
import_files -library work -hdl_source hdl/spwrecvfront_generic.vhd
import_files -library work -hdl_source hdl/spwxmit.vhd
import_files -library work -hdl_source hdl/spwstream.vhd
import_files -library work -hdl_source hdl/spacewire_light_wrapper.vhd
import_files -library work -hdl_source hdl/dma_reset_manager.vhd
import_files -library work -hdl_source hdl/spacewire_gpio_bridge.vhd

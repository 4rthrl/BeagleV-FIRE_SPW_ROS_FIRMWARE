#This Tcl file sources other Tcl files to build the design(on which recursive export is run) in a bottom-up fashion

#Sourcing the Tcl file in which all the HDL source files used in the design are imported or linked
source hdl_source.tcl
build_design_hierarchy

#Sourcing the Tcl files in which HDL+ core definitions are created for HDL modules
source components/APB_ARBITER.tcl 
source components/AXI_ADDRESS_SHIM.tcl 
source components/spacewire_apb_wrapper.tcl 
source components/spacewire_axis_rx_bridge.tcl 
source components/spacewire_debug_monitor.tcl 
source components/spacewire_light_wrapper.tcl 
source components/dma_reset_manager.tcl 
source components/spacewire_gpio_bridge.tcl 
build_design_hierarchy

#Sourcing the Tcl files for creating individual components under the top level
source components/FIC3_INITIATOR.tcl 
source components/MIV_IHC_C0.tcl 
source components/BVF_RISCV_SUBSYSTEM.tcl 
source components/APB_BUS_CONVERTER.tcl 
source components/CAPE_DEFAULT_GPIOS.tcl 
source components/corepwm_C1.tcl 
source components/CAPE_PWM.tcl 
source components/CoreAPB3_CAPE.tcl 
source components/CoreGPIO_P8_UPPER.tcl 
source components/P8_GPIO_UPPER.tcl 
source components/CoreGPIO_P9.tcl 
source components/P9_GPIO.tcl 
source components/CAPE.tcl 
source components/CLK_DIV.tcl 
source components/CORERESET.tcl 
source components/FPGA_CCC_C0.tcl 
source components/GLITCHLESS_MUX.tcl 
source components/INIT_MONITOR.tcl 
source components/OSCILLATOR_160MHz.tcl 
source components/PCIE_REF_CLK.tcl 
source components/PF_CCC_ADC.tcl 
source components/TRANSMIT_PLL.tcl 
source components/CLOCKS_AND_RESETS.tcl 
source components/COREAXI4DMACONTROLLER_C0.tcl 
source components/COREAXI4INTERCONNECT_C2.tcl 
source components/COREAXI4INTERCONNECT_C3.tcl 
source components/FIC_1_INITIATOR.tcl 
source components/PCIE_INITIATOR.tcl 
source components/PF_PCIE_C0.tcl 
source components/M2_INTERFACE.tcl 
source components/SPACEWIRE_INTERFACE.tcl 
source components/DEFAULT_7CFE21AE5790E8F36A9F43.tcl 
build_design_hierarchy

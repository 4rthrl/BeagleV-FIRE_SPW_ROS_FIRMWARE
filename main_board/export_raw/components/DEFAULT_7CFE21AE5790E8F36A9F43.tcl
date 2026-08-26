# Creating SmartDesign "DEFAULT_7CFE21AE5790E8F36A9F43"
set sd_name {DEFAULT_7CFE21AE5790E8F36A9F43}
create_smartdesign -sd_name ${sd_name}

# Disable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 0

# Create top level Scalar Ports
sd_create_scalar_port -sd_name ${sd_name} -port_name {ADC_IRQn} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {EMMC_STRB} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {M2_PER0_N} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {M2_PER0_P} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {M2_UART_CTS} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {M2_UART_RXD} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {PHY_INTn} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {REFCLK_N} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {REFCLK} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {SD_DET} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {SGMII_RX0_N} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {SGMII_RX0_P} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {SGMII_RX1_N} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {SGMII_RX1_P} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {UART0_RXD} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {USB0_CLK} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {USB0_DIR} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {USB0_NXT} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {USB0_OCn} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {USER_BUTTON} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {XCVR_0A_REFCLK_N} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {XCVR_0A_REFCLK_P} -port_direction {IN} -port_is_pad {1}

sd_create_scalar_port -sd_name ${sd_name} -port_name {ADC_MCLK} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {CKE} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {CK_N} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {CK} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {CSI1_PWND} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {CS} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {EMMC_CLK} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {EMMC_RSTN} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {M2_PERST0n} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {M2_PET0_N} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {M2_PET0_P} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {M2_UART_RTS} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {M2_UART_TXD} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {M2_W_DISABLE1} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {M2_W_DISABLE2} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {ODT} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {P9_42} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {PHY_MDC} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {PHY_RSTn} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {RESET_N} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {SGMII_TX0_N} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {SGMII_TX0_P} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {SGMII_TX1_N} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {SGMII_TX1_P} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {SPW_DATA_TX} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {SPW_STROBE_TX} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {UART0_TXD} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {USB0_RESETB} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {USB0_STP} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {VIO_ENABLE} -port_direction {OUT}

sd_create_scalar_port -sd_name ${sd_name} -port_name {ADC_CSn} -port_direction {INOUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {ADC_MISO} -port_direction {INOUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {ADC_MOSI} -port_direction {INOUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {ADC_SCK} -port_direction {INOUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {EMMC_CMD} -port_direction {INOUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {I2C_1_SCL} -port_direction {INOUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {I2C_1_SDA} -port_direction {INOUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {P9_41} -port_direction {INOUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {PHY_MDIO} -port_direction {INOUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {SD_CARD_CS} -port_direction {INOUT} -port_is_pad {1}

# Create top level Bus Ports
sd_create_bus_port -sd_name ${sd_name} -port_name {CA} -port_direction {OUT} -port_range {[5:0]} -port_is_pad {1}
sd_create_bus_port -sd_name ${sd_name} -port_name {DM} -port_direction {OUT} -port_range {[3:0]} -port_is_pad {1}

sd_create_bus_port -sd_name ${sd_name} -port_name {DQS_N} -port_direction {INOUT} -port_range {[3:0]} -port_is_pad {1}
sd_create_bus_port -sd_name ${sd_name} -port_name {DQS} -port_direction {INOUT} -port_range {[3:0]} -port_is_pad {1}
sd_create_bus_port -sd_name ${sd_name} -port_name {DQ} -port_direction {INOUT} -port_range {[31:0]} -port_is_pad {1}
sd_create_bus_port -sd_name ${sd_name} -port_name {EMMC_DATA} -port_direction {INOUT} -port_range {[7:0]} -port_is_pad {1}
sd_create_bus_port -sd_name ${sd_name} -port_name {P8} -port_direction {INOUT} -port_range {[46:3]} -port_is_pad {1}
sd_create_bus_port -sd_name ${sd_name} -port_name {P9} -port_direction {INOUT} -port_range {[31:11]} -port_is_pad {1}
sd_create_bus_port -sd_name ${sd_name} -port_name {USB0_DATA} -port_direction {INOUT} -port_range {[7:0]} -port_is_pad {1}

sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[11:11]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[12:12]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[13:13]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[14:14]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[15:15]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[16:16]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[17:17]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[18:18]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[19:19]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[20:20]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[21:21]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[22:22]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[23:23]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[24:24]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[25:25]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[26:26]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[27:27]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[28:28]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[29:29]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[30:30]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {P9} -pin_slices {[31:31]}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {M2_W_DISABLE1} -value {GND}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {M2_W_DISABLE2} -value {GND}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {CSI1_PWND} -value {VCC}
# Add BVF_RISCV_SUBSYSTEM instance
sd_instantiate_component -sd_name ${sd_name} -component_name {BVF_RISCV_SUBSYSTEM} -instance_name {BVF_RISCV_SUBSYSTEM}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {BVF_RISCV_SUBSYSTEM:MSS_INT_F2M} -pin_slices {[47:8]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {BVF_RISCV_SUBSYSTEM:MSS_INT_F2M} -pin_slices {[58:48]}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {BVF_RISCV_SUBSYSTEM:MSS_INT_F2M[58:48]} -value {GND}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {BVF_RISCV_SUBSYSTEM:MSS_INT_F2M} -pin_slices {[7:3]}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {BVF_RISCV_SUBSYSTEM:MSS_INT_F2M[7:3]} -value {GND}
sd_create_pin_group -sd_name ${sd_name} -group_name {USB_IN} -instance_name {BVF_RISCV_SUBSYSTEM} -pin_names {"USB_OCn" "USB_CLK" "USB_DIR" "USB_NXT" }
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {BVF_RISCV_SUBSYSTEM:CAN_0_TXBUS}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {BVF_RISCV_SUBSYSTEM:CAN_0_TX_EBL}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {BVF_RISCV_SUBSYSTEM:CAN_0_RXBUS} -value {GND}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {BVF_RISCV_SUBSYSTEM:CAN_1_TXBUS}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {BVF_RISCV_SUBSYSTEM:CAN_1_TX_EBL}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {BVF_RISCV_SUBSYSTEM:CAN_1_RXBUS} -value {GND}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {BVF_RISCV_SUBSYSTEM:MMUART_3_RXD} -value {GND}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {BVF_RISCV_SUBSYSTEM:MMUART_3_TXD}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {BVF_RISCV_SUBSYSTEM:MAC_1_MDI_F2M} -value {GND}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {BVF_RISCV_SUBSYSTEM:MAC_1_MDO_OE_M2F}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {BVF_RISCV_SUBSYSTEM:MAC_1_MDC_M2F}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {BVF_RISCV_SUBSYSTEM:MAC_1_MDO_M2F}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {BVF_RISCV_SUBSYSTEM:FIC_0_AXI4_TARGET}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {BVF_RISCV_SUBSYSTEM:CSI_APB_MTARGET}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {BVF_RISCV_SUBSYSTEM:HSI_APB_MTARGET}



# Add CAPE instance
sd_instantiate_component -sd_name ${sd_name} -component_name {CAPE} -instance_name {CAPE}



# Add CLOCKS_AND_RESETS instance
sd_instantiate_component -sd_name ${sd_name} -component_name {CLOCKS_AND_RESETS} -instance_name {CLOCKS_AND_RESETS}



# Add COREAXI4DMACONTROLLER_C0_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {COREAXI4DMACONTROLLER_C0} -instance_name {COREAXI4DMACONTROLLER_C0_0}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {COREAXI4DMACONTROLLER_C0_0:STRTDMAOP} -value {GND}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {COREAXI4DMACONTROLLER_C0_0:INTERRUPT}



# Add COREAXI4INTERCONNECT_C0_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {COREAXI4INTERCONNECT_C2} -instance_name {COREAXI4INTERCONNECT_C0_0}



# Add COREAXI4INTERCONNECT_C1_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {COREAXI4INTERCONNECT_C3} -instance_name {COREAXI4INTERCONNECT_C1_0}



# Add dma_reset_manager_0 instance
sd_instantiate_hdl_core -sd_name ${sd_name} -hdl_core_name {dma_reset_manager} -instance_name {dma_reset_manager_0}
# Exporting Parameters of instance dma_reset_manager_0
sd_configure_core_instance -sd_name ${sd_name} -instance_name {dma_reset_manager_0} -params {\
"RESET_CYCLES:16" }\
-validate_rules 0
sd_save_core_instance_config -sd_name ${sd_name} -instance_name {dma_reset_manager_0}
sd_update_instance -sd_name ${sd_name} -instance_name {dma_reset_manager_0}



# Add M2_INTERFACE_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {M2_INTERFACE} -instance_name {M2_INTERFACE_0}



# Add spacewire_gpio_bridge_0 instance
sd_instantiate_hdl_core -sd_name ${sd_name} -hdl_core_name {spacewire_gpio_bridge} -instance_name {spacewire_gpio_bridge_0}



# Add SPACEWIRE_INTERFACE_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {SPACEWIRE_INTERFACE} -instance_name {SPACEWIRE_INTERFACE_0}
sd_show_bif_pins -sd_name ${sd_name} -bif_pin_name {SPACEWIRE_INTERFACE_0:M_AXIS} -pin_names {SPACEWIRE_INTERFACE_0:M_AXIS_m_axis_tvalid_o}
sd_show_bif_pins -sd_name ${sd_name} -bif_pin_name {SPACEWIRE_INTERFACE_0:M_AXIS} -pin_names {SPACEWIRE_INTERFACE_0:M_AXIS_m_axis_tready_i}
sd_show_bif_pins -sd_name ${sd_name} -bif_pin_name {SPACEWIRE_INTERFACE_0:M_AXIS} -pin_names {SPACEWIRE_INTERFACE_0:M_AXIS_m_axis_tdata_o}
sd_show_bif_pins -sd_name ${sd_name} -bif_pin_name {SPACEWIRE_INTERFACE_0:M_AXIS} -pin_names {SPACEWIRE_INTERFACE_0:M_AXIS_m_axis_tstrb_o}
sd_show_bif_pins -sd_name ${sd_name} -bif_pin_name {SPACEWIRE_INTERFACE_0:M_AXIS} -pin_names {SPACEWIRE_INTERFACE_0:M_AXIS_m_axis_tkeep_o}
sd_show_bif_pins -sd_name ${sd_name} -bif_pin_name {SPACEWIRE_INTERFACE_0:M_AXIS} -pin_names {SPACEWIRE_INTERFACE_0:M_AXIS_m_axis_tlast_o}
sd_show_bif_pins -sd_name ${sd_name} -bif_pin_name {SPACEWIRE_INTERFACE_0:M_AXIS} -pin_names {SPACEWIRE_INTERFACE_0:M_AXIS_m_axis_tid_o}
sd_show_bif_pins -sd_name ${sd_name} -bif_pin_name {SPACEWIRE_INTERFACE_0:M_AXIS} -pin_names {SPACEWIRE_INTERFACE_0:M_AXIS_m_axis_tdest_o}



# Add scalar net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"ADC_CSn" "BVF_RISCV_SUBSYSTEM:ADC_CSn" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"ADC_IRQn" "BVF_RISCV_SUBSYSTEM:ADC_IRQn" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"ADC_MCLK" "CLOCKS_AND_RESETS:ADC_MCLK_4_915MHz" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"ADC_MISO" "BVF_RISCV_SUBSYSTEM:ADC_MISO" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"ADC_MOSI" "BVF_RISCV_SUBSYSTEM:ADC_MOSI" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"ADC_SCK" "BVF_RISCV_SUBSYSTEM:ADC_SCK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:CK" "CK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:CKE" "CKE" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:CK_N" "CK_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:CS" "CS" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:EMMC_CLK" "EMMC_CLK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:EMMC_CMD" "EMMC_CMD" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:EMMC_RSTN" "EMMC_RSTN" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:EMMC_STRB" "EMMC_STRB" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:FIC_0_ACLK" "CLOCKS_AND_RESETS:FIC_0_ACLK" "COREAXI4INTERCONNECT_C0_0:M_CLK0" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:FIC_1_ACLK" "CLOCKS_AND_RESETS:FIC_1_ACLK" "M2_INTERFACE_0:ACLK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:FIC_2_ACLK" "CLOCKS_AND_RESETS:FIC_2_ACLK" "COREAXI4INTERCONNECT_C1_0:ACLK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:FIC_3_PCLK" "CAPE:PCLK" "CLOCKS_AND_RESETS:FIC_3_PCLK" "COREAXI4DMACONTROLLER_C0_0:CLOCK" "COREAXI4INTERCONNECT_C0_0:ACLK" "COREAXI4INTERCONNECT_C1_0:M_CLK0" "M2_INTERFACE_0:PCLK" "SPACEWIRE_INTERFACE_0:clk_i" "dma_reset_manager_0:clk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:I2C0_SCL" "P9[19:19]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:I2C0_SDA" "P9[20:20]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:I2C_1_SCL" "I2C_1_SCL" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:I2C_1_SDA" "I2C_1_SDA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:M2_UART_CTS" "M2_UART_CTS" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:M2_UART_RTS" "M2_UART_RTS" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:M2_UART_RXD" "M2_UART_RXD" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:M2_UART_TXD" "M2_UART_TXD" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:MMUART_2_RXD" "P9[26:26]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:MMUART_2_TXD" "P9[24:24]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:MMUART_4_RXD" "P9[11:11]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:MMUART_4_TXD" "P9[13:13]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:MSS_DLL_LOCKS" "CLOCKS_AND_RESETS:MSS_DLL_LOCKS" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:MSS_RESET_N_M2F" "CLOCKS_AND_RESETS:EXT_RST_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:ODT" "ODT" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:PCIE_INT" "M2_INTERFACE_0:PCIE_INTERRUPT" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:PHY_INTn" "PHY_INTn" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:PHY_MDC" "PHY_MDC" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:PHY_MDIO" "PHY_MDIO" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:PRESETN" "CAPE:PRESETN" "CLOCKS_AND_RESETS:FIC_3_FABRIC_RESET_N" "COREAXI4INTERCONNECT_C0_0:ARESETN" "M2_INTERFACE_0:PRESETN" "SPACEWIRE_INTERFACE_0:PRESETN" "dma_reset_manager_0:fabric_reset_n_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:REFCLK" "REFCLK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:REFCLK_N" "REFCLK_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:RESET_N" "RESET_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:SD_CARD_CS" "SD_CARD_CS" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:SD_DET" "SD_DET" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:SGMII_RX0_N" "SGMII_RX0_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:SGMII_RX0_P" "SGMII_RX0_P" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:SGMII_RX1_N" "SGMII_RX1_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:SGMII_RX1_P" "SGMII_RX1_P" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:SGMII_TX0_N" "SGMII_TX0_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:SGMII_TX0_P" "SGMII_TX0_P" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:SGMII_TX1_N" "SGMII_TX1_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:SGMII_TX1_P" "SGMII_TX1_P" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:SPI_0_CLK" "P9[22:22]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:SPI_0_DI" "P9[21:21]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:SPI_0_DO" "P9[18:18]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:SPI_0_SS1" "P9[17:17]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:SPI_1_CLK" "P9[31:31]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:SPI_1_DI" "P9[29:29]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:SPI_1_SS1" "P9[28:28]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:UART0_RXD" "UART0_RXD" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:UART0_TXD" "UART0_TXD" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:USB_CLK" "USB0_CLK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:USB_DIR" "USB0_DIR" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:USB_NXT" "USB0_NXT" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:USB_OCn" "USB0_OCn" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:USB_STP" "USB0_STP" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:USER_BUTTON" "USER_BUTTON" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:VIO_ENABLE" "VIO_ENABLE" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CAPE:P9_14" "P9[14:14]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CAPE:P9_16" "P9[16:16]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CAPE:P9_PIN12" "P9[12:12]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CAPE:P9_PIN15" "P9[15:15]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CAPE:P9_PIN23" "P9[23:23]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CAPE:P9_PIN25" "P9[25:25]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CAPE:P9_PIN27" "P9[27:27]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CAPE:P9_PIN30" "P9[30:30]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CAPE:P9_PIN41" "P9_41" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CAPE:P9_PIN42" "P9_42" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CLOCKS_AND_RESETS:FIC_0_FABRIC_RESET_N" "PHY_RSTn" "USB0_RESETB" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CLOCKS_AND_RESETS:FIC_1_FABRIC_RESET_N" "M2_INTERFACE_0:ARESETN" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CLOCKS_AND_RESETS:FIC_2_FABRIC_RESET_N" "COREAXI4INTERCONNECT_C1_0:ARESETN" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CLOCKS_AND_RESETS:PCIE_INIT_DONE" "M2_INTERFACE_0:PCIE_INIT_DONE" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CLOCKS_AND_RESETS:PCIe_CLK_125MHz" "M2_INTERFACE_0:PCIE_0_TL_CLK_125MHz" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CLOCKS_AND_RESETS:PCIe_REFERENCE_CLK" "M2_INTERFACE_0:PCIE_REF_CLK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CLOCKS_AND_RESETS:XCVR_0A_REFCLK_N" "XCVR_0A_REFCLK_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CLOCKS_AND_RESETS:XCVR_0A_REFCLK_P" "XCVR_0A_REFCLK_P" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"COREAXI4DMACONTROLLER_C0_0:RESETN" "dma_reset_manager_0:dma_reset_n_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"COREAXI4DMACONTROLLER_C0_0:TLAST" "SPACEWIRE_INTERFACE_0:M_AXIS_m_axis_tlast_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"COREAXI4DMACONTROLLER_C0_0:TREADY" "SPACEWIRE_INTERFACE_0:M_AXIS_m_axis_tready_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"COREAXI4DMACONTROLLER_C0_0:TVALID" "SPACEWIRE_INTERFACE_0:M_AXIS_m_axis_tvalid_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"M2_INTERFACE_0:M2_PERST0n" "M2_PERST0n" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"M2_INTERFACE_0:PCIESS_LANE_RXD0_N" "M2_PER0_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"M2_INTERFACE_0:PCIESS_LANE_RXD0_P" "M2_PER0_P" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"M2_INTERFACE_0:PCIESS_LANE_TXD0_N" "M2_PET0_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"M2_INTERFACE_0:PCIESS_LANE_TXD0_P" "M2_PET0_P" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"SPACEWIRE_INTERFACE_0:dma_recovery_req_o" "dma_reset_manager_0:recovery_req_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"SPACEWIRE_INTERFACE_0:spw_data_in_i" "spacewire_gpio_bridge_0:spw_data_rx_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"SPACEWIRE_INTERFACE_0:spw_data_out_o" "SPW_DATA_TX" "spacewire_gpio_bridge_0:spw_data_tx_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"SPACEWIRE_INTERFACE_0:spw_strobe_in_i" "spacewire_gpio_bridge_0:spw_strobe_rx_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"SPACEWIRE_INTERFACE_0:spw_strobe_out_o" "SPW_STROBE_TX" "spacewire_gpio_bridge_0:spw_strobe_tx_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dma_reset_manager_0:bridge_reset_n_o" "spacewire_gpio_bridge_0:reset_n_i" }

# Add bus net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:CA" "CA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:DM" "DM" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:DQ" "DQ" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:DQS" "DQS" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:DQS_N" "DQS_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:EMMC_DATA" "EMMC_DATA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:GPIO_2_F2M" "spacewire_gpio_bridge_0:gpio_in_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:GPIO_2_M2F" "SPACEWIRE_INTERFACE_0:gpio_out_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:GPIO_2_OE_M2F" "SPACEWIRE_INTERFACE_0:gpio_enable_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:MSS_INT_F2M[47:8]" "CAPE:INT" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:USB_DATA" "USB0_DATA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CAPE:GPIO_IN" "spacewire_gpio_bridge_0:gpio_in_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CAPE:GPIO_OE" "spacewire_gpio_bridge_0:gpio_oe_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CAPE:GPIO_OUT" "spacewire_gpio_bridge_0:gpio_out_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CAPE:P8" "P8" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"COREAXI4DMACONTROLLER_C0_0:TDATA" "SPACEWIRE_INTERFACE_0:M_AXIS_m_axis_tdata_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"COREAXI4DMACONTROLLER_C0_0:TDEST" "SPACEWIRE_INTERFACE_0:M_AXIS_m_axis_tdest_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"COREAXI4DMACONTROLLER_C0_0:TID" "SPACEWIRE_INTERFACE_0:M_AXIS_m_axis_tid_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"COREAXI4DMACONTROLLER_C0_0:TKEEP" "SPACEWIRE_INTERFACE_0:M_AXIS_m_axis_tkeep_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"COREAXI4DMACONTROLLER_C0_0:TSTRB" "SPACEWIRE_INTERFACE_0:M_AXIS_m_axis_tstrb_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"SPACEWIRE_INTERFACE_0:modified_gpio_enable_o" "spacewire_gpio_bridge_0:gpio_oe_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"SPACEWIRE_INTERFACE_0:modified_gpio_o" "spacewire_gpio_bridge_0:gpio_out_i" }

# Add bus interface net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:CAPE_APB_MTARGET" "CAPE:APB_SLAVE" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:FIC_0_AXI4_INITIATOR" "COREAXI4INTERCONNECT_C0_0:AXI4mmaster0" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:FIC_1_AXI4_INITIATOR" "M2_INTERFACE_0:AXI_TARGET" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:FIC_1_AXI4_TARGET" "M2_INTERFACE_0:AXI4_INITIATOR" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:FIC_2_AXI4_TARGET" "COREAXI4INTERCONNECT_C1_0:AXI4mslave0" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:M2_APB_MTARGET" "M2_INTERFACE_0:APB_TARGET" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"BVF_RISCV_SUBSYSTEM:SPACEWIRE_APB_MTARGET" "SPACEWIRE_INTERFACE_0:APBslave" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CLOCKS_AND_RESETS:CLKS_TO_XCVR" "M2_INTERFACE_0:CLKS_FROM_TXPLL_TO_PCIE_0" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"COREAXI4DMACONTROLLER_C0_0:AXI4InitiatorDMA_IF" "COREAXI4INTERCONNECT_C1_0:AXI4mmaster0" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"COREAXI4DMACONTROLLER_C0_0:AXI4TargetCtrl_IF" "COREAXI4INTERCONNECT_C0_0:AXI4mslave0" }

# Re-enable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 1
# Save the SmartDesign 
save_smartdesign -sd_name ${sd_name}
# Generate SmartDesign "DEFAULT_7CFE21AE5790E8F36A9F43"
generate_component -component_name ${sd_name}

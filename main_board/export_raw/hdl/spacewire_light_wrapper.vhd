library ieee;
use ieee.std_logic_1164.all;

library work;
use work.spwpkg.all;


entity spacewire_light_wrapper is
    port (

        -----------------------------------------------------------------------
        -- Clock and active-high reset
        -----------------------------------------------------------------------
        clk_i               : in  std_logic;
        rst_i               : in  std_logic;


        -----------------------------------------------------------------------
        -- Link control
        -----------------------------------------------------------------------
        autostart_i         : in  std_logic;
        linkstart_i         : in  std_logic;
        linkdisable_i       : in  std_logic;
        txdivcnt_i          : in  std_logic_vector(7 downto 0);


        -----------------------------------------------------------------------
        -- Transmit FIFO interface
        -----------------------------------------------------------------------
        tx_write_i          : in  std_logic;
        tx_flag_i           : in  std_logic;
        tx_data_i           : in  std_logic_vector(7 downto 0);

        tx_ready_o          : out std_logic;
        tx_half_full_o      : out std_logic;


        -----------------------------------------------------------------------
        -- Receive FIFO interface
        -----------------------------------------------------------------------
        rx_valid_o          : out std_logic;
        rx_flag_o           : out std_logic;
        rx_data_o           : out std_logic_vector(7 downto 0);
        rx_half_full_o      : out std_logic;

        rx_read_i           : in  std_logic;


        -----------------------------------------------------------------------
        -- Link status
        -----------------------------------------------------------------------
        started_o           : out std_logic;
        connecting_o        : out std_logic;
        running_o           : out std_logic;


        -----------------------------------------------------------------------
        -- Link errors
        -----------------------------------------------------------------------
        err_disconnect_o    : out std_logic;
        err_parity_o        : out std_logic;
        err_escape_o        : out std_logic;
        err_credit_o        : out std_logic;


        -----------------------------------------------------------------------
        -- Hardware debug outputs
        --
        -- These are observation-only signals from inside SpaceWire Light.
        -- They will be connected to the separate spacewire_debug_monitor block.
        -----------------------------------------------------------------------

        -- Encoded internal link state:
        --   000 = ErrorReset
        --   001 = ErrorWait
        --   010 = Ready
        --   011 = Started
        --   100 = Connecting
        --   101 = Run
        dbg_state_o         : out std_logic_vector(2 downto 0);

        -- Flow-control values.
        dbg_tx_credit_o     : out std_logic_vector(5 downto 0);
        dbg_rx_credit_o     : out std_logic_vector(5 downto 0);
        dbg_rxroom_o        : out std_logic_vector(5 downto 0);

        -- Raw receiver activity.
        dbg_gotbit_o        : out std_logic;
        dbg_gotnull_o       : out std_logic;
        dbg_gotfct_o        : out std_logic;
        dbg_rxchar_o        : out std_logic;
        dbg_rxflag_o        : out std_logic;
        dbg_rxdata_o        : out std_logic_vector(7 downto 0);

        -- Flow-control / transmitter activity.
        dbg_xmit_fct_in_o   : out std_logic;
        dbg_fctack_o        : out std_logic;
        dbg_txack_o         : out std_logic;

        -- Raw receiver errors before Run-state filtering.
        dbg_errdisc_raw_o   : out std_logic;
        dbg_errpar_raw_o    : out std_logic;
        dbg_erresc_raw_o    : out std_logic;

        -- Exact credit-error causes.
        dbg_credit_fct_o    : out std_logic;
        dbg_credit_nchar_o  : out std_logic;


        -----------------------------------------------------------------------
        -- Logical SpaceWire Data/Strobe signals
        -----------------------------------------------------------------------
        spw_data_in_i       : in  std_logic;
        spw_strobe_in_i     : in  std_logic;

        spw_data_out_o      : out std_logic;
        spw_strobe_out_o    : out std_logic
    );

end entity spacewire_light_wrapper;


architecture rtl of spacewire_light_wrapper is

begin


    ---------------------------------------------------------------------------
    -- SpaceWire Light core
    ---------------------------------------------------------------------------
    SpaceWireCore : entity work.spwstream

        generic map (

            -------------------------------------------------------------------
            -- System clock remains 50 MHz.
            --
            -- The temporary 2 Mbit/s startup rate is implemented inside
            -- spwstream through default_divcnt. sysfreq must continue to match
            -- the real system clock.
            -------------------------------------------------------------------
            sysfreq          => 50.0e6,
            txclkfreq        => 0.0,

            rximpl           => impl_generic,
            rxchunk          => 1,

            tximpl           => impl_generic,

            rxfifosize_bits  => 6,
            txfifosize_bits  => 6
        )

        port map (

            -------------------------------------------------------------------
            -- Clocks and reset
            -------------------------------------------------------------------
            clk             => clk_i,
            rxclk           => clk_i,
            txclk           => clk_i,
            rst             => rst_i,


            -------------------------------------------------------------------
            -- Link management
            -------------------------------------------------------------------
            autostart       => autostart_i,
            linkstart       => linkstart_i,
            linkdis         => linkdisable_i,
            txdivcnt        => txdivcnt_i,


            -------------------------------------------------------------------
            -- Time-code transmit interface: unused
            -------------------------------------------------------------------
            tick_in         => '0',
            ctrl_in         => "00",
            time_in         => "000000",


            -------------------------------------------------------------------
            -- Transmit FIFO
            -------------------------------------------------------------------
            txwrite         => tx_write_i,
            txflag          => tx_flag_i,
            txdata          => tx_data_i,

            txrdy           => tx_ready_o,
            txhalff         => tx_half_full_o,


            -------------------------------------------------------------------
            -- Time-code receive interface: unused
            -------------------------------------------------------------------
            tick_out        => open,
            ctrl_out        => open,
            time_out        => open,


            -------------------------------------------------------------------
            -- Receive FIFO
            -------------------------------------------------------------------
            rxvalid         => rx_valid_o,
            rxhalff         => rx_half_full_o,
            rxflag          => rx_flag_o,
            rxdata          => rx_data_o,
            rxread          => rx_read_i,


            -------------------------------------------------------------------
            -- Link status
            -------------------------------------------------------------------
            started         => started_o,
            connecting      => connecting_o,
            running         => running_o,


            -------------------------------------------------------------------
            -- Error outputs
            -------------------------------------------------------------------
            errdisc         => err_disconnect_o,
            errpar          => err_parity_o,
            erresc          => err_escape_o,
            errcred         => err_credit_o,


            -------------------------------------------------------------------
            -- Hardware debug outputs
            -------------------------------------------------------------------

            -- Internal state and flow control.
            dbg_state          => dbg_state_o,
            dbg_tx_credit      => dbg_tx_credit_o,
            dbg_rx_credit      => dbg_rx_credit_o,
            dbg_rxroom         => dbg_rxroom_o,

            -- Receiver activity.
            dbg_gotbit         => dbg_gotbit_o,
            dbg_gotnull        => dbg_gotnull_o,
            dbg_gotfct         => dbg_gotfct_o,
            dbg_rxchar         => dbg_rxchar_o,
            dbg_rxflag         => dbg_rxflag_o,
            dbg_rxdata         => dbg_rxdata_o,

            -- Transmitter / flow-control activity.
            dbg_xmit_fct_in    => dbg_xmit_fct_in_o,
            dbg_fctack         => dbg_fctack_o,
            dbg_txack          => dbg_txack_o,

            -- Raw receiver errors.
            dbg_errdisc_raw    => dbg_errdisc_raw_o,
            dbg_errpar_raw     => dbg_errpar_raw_o,
            dbg_erresc_raw     => dbg_erresc_raw_o,

            -- Exact credit-error causes.
            dbg_credit_fct     => dbg_credit_fct_o,
            dbg_credit_nchar   => dbg_credit_nchar_o,


            -------------------------------------------------------------------
            -- Logical Data/Strobe interface
            -------------------------------------------------------------------
            spw_di          => spw_data_in_i,
            spw_si          => spw_strobe_in_i,

            spw_do          => spw_data_out_o,
            spw_so          => spw_strobe_out_o
        );


end architecture rtl;
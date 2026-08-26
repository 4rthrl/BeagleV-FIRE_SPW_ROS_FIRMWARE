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

    SpaceWireCore : entity work.spwstream
        generic map (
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
            -- Logical Data/Strobe interface
            -------------------------------------------------------------------
            spw_di          => spw_data_in_i,
            spw_si          => spw_strobe_in_i,
            spw_do          => spw_data_out_o,
            spw_so          => spw_strobe_out_o
        );

end architecture rtl;

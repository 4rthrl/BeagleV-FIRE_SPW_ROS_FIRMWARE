library ieee;
use ieee.std_logic_1164.all;

-------------------------------------------------------------------------------
-- SpaceWire GPIO Bridge
--
-- Single-ended diagnostic mapping:
--
--   P8[27] -> GPIO_24_PAD -> TX DATA
--   P8[28] -> GPIO_25_PAD -> TX STROBE
--   P8[29] -> GPIO_26_PAD -> RX DATA
--   P8[30] -> GPIO_27_PAD -> RX STROBE
--
-- The previous differential SpaceWire GPIO channels are explicitly disabled
-- so that the old BIBUF_DIFF instances cannot accidentally drive their pins.
--
-- reset_n_i must be connected to:
--   CLOCKS_AND_RESETS:FIC_3_FABRIC_RESET_N
-------------------------------------------------------------------------------

entity spacewire_gpio_bridge is
    port (
        -----------------------------------------------------------------------
        -- GPIO signals from the RISC-V / MSS subsystem
        -----------------------------------------------------------------------
        gpio_out_i : in std_logic_vector(27 downto 0);
        gpio_oe_i  : in std_logic_vector(27 downto 0);

        -----------------------------------------------------------------------
        -- GPIO signals coming back from CAPE_DEFAULT_GPIOS
        -----------------------------------------------------------------------
        gpio_in_i : in std_logic_vector(27 downto 0);

        -----------------------------------------------------------------------
        -- GPIO signals towards CAPE_DEFAULT_GPIOS
        -----------------------------------------------------------------------
        gpio_out_o : out std_logic_vector(27 downto 0);
        gpio_oe_o  : out std_logic_vector(27 downto 0);

        -----------------------------------------------------------------------
        -- GPIO input signals returned to the RISC-V / MSS subsystem
        -----------------------------------------------------------------------
        gpio_in_o : out std_logic_vector(27 downto 0);

        -----------------------------------------------------------------------
        -- Fabric reset
        --
        -- Active low.
        --
        -- Connect to:
        -- CLOCKS_AND_RESETS:FIC_3_FABRIC_RESET_N
        -----------------------------------------------------------------------
        reset_n_i : in std_logic;

        -----------------------------------------------------------------------
        -- SpaceWire transmit signals from SpaceWire Light
        -----------------------------------------------------------------------
        spw_data_tx_i   : in std_logic;
        spw_strobe_tx_i : in std_logic;

        -----------------------------------------------------------------------
        -- SpaceWire receive signals towards SpaceWire Light
        -----------------------------------------------------------------------
        spw_data_rx_o   : out std_logic;
        spw_strobe_rx_o : out std_logic
    );
end entity spacewire_gpio_bridge;


architecture rtl of spacewire_gpio_bridge is

    ---------------------------------------------------------------------------
    -- New single-ended diagnostic GPIO channels.
    --
    -- GPIO_24_PAD -> P8[27] -> TX DATA
    -- GPIO_25_PAD -> P8[28] -> TX STROBE
    -- GPIO_26_PAD -> P8[29] -> RX DATA
    -- GPIO_27_PAD -> P8[30] -> RX STROBE
    ---------------------------------------------------------------------------
    constant SPW_DATA_TX_GPIO   : natural := 24;
    constant SPW_STROBE_TX_GPIO : natural := 25;

    constant SPW_DATA_RX_GPIO   : natural := 26;
    constant SPW_STROBE_RX_GPIO : natural := 27;


    ---------------------------------------------------------------------------
    -- Previous differential GPIO channels.
    --
    -- These still physically connect to the existing BIBUF_DIFF instances,
    -- but are disabled during the single-ended diagnostic.
    ---------------------------------------------------------------------------
    constant OLD_SPW_DATA_TX_GPIO   : natural := 13;
    constant OLD_SPW_STROBE_TX_GPIO : natural := 15;

    constant OLD_SPW_DATA_RX_GPIO   : natural := 18;
    constant OLD_SPW_STROBE_RX_GPIO : natural := 20;

begin

    ---------------------------------------------------------------------------
    -- GPIO output routing
    ---------------------------------------------------------------------------
    process (
        gpio_out_i,
        gpio_oe_i,
        reset_n_i,
        spw_data_tx_i,
        spw_strobe_tx_i
    )
        variable gpio_out_v : std_logic_vector(27 downto 0);
        variable gpio_oe_v  : std_logic_vector(27 downto 0);
    begin

        -----------------------------------------------------------------------
        -- Default behavior:
        -- preserve all normal MSS GPIO functionality.
        -----------------------------------------------------------------------
        gpio_out_v := gpio_out_i;
        gpio_oe_v  := gpio_oe_i;


        -----------------------------------------------------------------------
        -- Disable the previous differential SpaceWire channels.
        --
        -- Their BIBUF_DIFF instances remain present in CAPE_DEFAULT_GPIOS,
        -- but their output enables are forced low.
        -----------------------------------------------------------------------
        gpio_out_v(OLD_SPW_DATA_TX_GPIO)   := '0';
        gpio_oe_v(OLD_SPW_DATA_TX_GPIO)    := '0';

        gpio_out_v(OLD_SPW_STROBE_TX_GPIO) := '0';
        gpio_oe_v(OLD_SPW_STROBE_TX_GPIO)  := '0';

        gpio_out_v(OLD_SPW_DATA_RX_GPIO)    := '0';
        gpio_oe_v(OLD_SPW_DATA_RX_GPIO)     := '0';

        gpio_out_v(OLD_SPW_STROBE_RX_GPIO)  := '0';
        gpio_oe_v(OLD_SPW_STROBE_RX_GPIO)   := '0';


        -----------------------------------------------------------------------
        -- Single-ended SpaceWire TX DATA
        --
        -- GPIO_OUT[24] -> GPIO_24_PAD -> P8[27]
        --
        -- reset_n_i = 0:
        --   output disabled / Hi-Z
        --
        -- reset_n_i = 1:
        --   P8[27] actively drives spw_data_tx_i
        -----------------------------------------------------------------------
        gpio_out_v(SPW_DATA_TX_GPIO) := spw_data_tx_i;
        gpio_oe_v(SPW_DATA_TX_GPIO)  := reset_n_i;


        -----------------------------------------------------------------------
        -- Single-ended SpaceWire TX STROBE
        --
        -- GPIO_OUT[25] -> GPIO_25_PAD -> P8[28]
        -----------------------------------------------------------------------
        gpio_out_v(SPW_STROBE_TX_GPIO) := spw_strobe_tx_i;
        gpio_oe_v(SPW_STROBE_TX_GPIO)  := reset_n_i;


        -----------------------------------------------------------------------
        -- Single-ended SpaceWire RX DATA
        --
        -- P8[29] -> GPIO_26_PAD -> GPIO_IN[26]
        --
        -- Keep output disabled so the pin is input-only.
        -----------------------------------------------------------------------
        gpio_out_v(SPW_DATA_RX_GPIO) := '0';
        gpio_oe_v(SPW_DATA_RX_GPIO)  := '0';


        -----------------------------------------------------------------------
        -- Single-ended SpaceWire RX STROBE
        --
        -- P8[30] -> GPIO_27_PAD -> GPIO_IN[27]
        --
        -- Keep output disabled so the pin is input-only.
        -----------------------------------------------------------------------
        gpio_out_v(SPW_STROBE_RX_GPIO) := '0';
        gpio_oe_v(SPW_STROBE_RX_GPIO)  := '0';


        -----------------------------------------------------------------------
        -- Drive modified GPIO buses towards CAPE_DEFAULT_GPIOS.
        -----------------------------------------------------------------------
        gpio_out_o <= gpio_out_v;
        gpio_oe_o  <= gpio_oe_v;

    end process;


    ---------------------------------------------------------------------------
    -- Preserve the complete GPIO input bus towards the MSS.
    ---------------------------------------------------------------------------
    gpio_in_o <= gpio_in_i;


    ---------------------------------------------------------------------------
    -- Single-ended SpaceWire RX extraction
    --
    -- P8[29] -> GPIO_IN[26] -> SpaceWire DATA input
    -- P8[30] -> GPIO_IN[27] -> SpaceWire STROBE input
    ---------------------------------------------------------------------------
    spw_data_rx_o   <= gpio_in_i(SPW_DATA_RX_GPIO);
    spw_strobe_rx_o <= gpio_in_i(SPW_STROBE_RX_GPIO);

end architecture rtl;
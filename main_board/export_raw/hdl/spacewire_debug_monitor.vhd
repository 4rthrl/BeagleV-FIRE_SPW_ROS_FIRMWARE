--------------------------------------------------------------------------------
-- Company: OIP
--
-- File: spacewire_debug_monitor.vhd
--
-- Description:
--
-- Hardware debug monitor for the SpaceWire Light core.
--
-- This block observes internal SpaceWire protocol state and physical
-- Data/Strobe inputs. It does not influence the SpaceWire protocol logic.
--
-- The monitor provides:
--
--   * live protocol state
--   * sticky event flags
--   * a frozen snapshot of the first detected fault
--   * Data input transition counter
--   * Strobe input transition counter
--
-- The fault snapshot remains frozen until debug_clear_i is asserted or the
-- complete FPGA fabric is reset. A normal SpaceWire link reset / ErrorReset
-- transition does not clear the snapshot.
--
-- Target device:
-- PolarFire SoC MPFS025T-FCVG484
--
-- Author: Arthur Lenders
--------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity spacewire_debug_monitor is

    port (

        -----------------------------------------------------------------------
        -- Clock and active-high reset
        -----------------------------------------------------------------------
        clk_i                   : in  std_logic;
        rst_i                   : in  std_logic;


        -----------------------------------------------------------------------
        -- Monitor control
        --
        -- A one-clock pulse on debug_clear_i clears:
        --
        --   * sticky events
        --   * frozen fault snapshot
        --   * Data transition counter
        --   * Strobe transition counter
        --
        -- It does NOT reset the SpaceWire core.
        -----------------------------------------------------------------------
        debug_clear_i           : in  std_logic;


        -----------------------------------------------------------------------
        -- Internal link-controller state
        -----------------------------------------------------------------------

        -- Encoded state:
        --
        --   000 = ErrorReset
        --   001 = ErrorWait
        --   010 = Ready
        --   011 = Started
        --   100 = Connecting
        --   101 = Run
        dbg_state_i             : in  std_logic_vector(2 downto 0);

        -- Current flow-control counters.
        dbg_tx_credit_i         : in  std_logic_vector(5 downto 0);
        dbg_rx_credit_i         : in  std_logic_vector(5 downto 0);

        -- Current amount of room advertised by the RX FIFO logic.
        dbg_rxroom_i            : in  std_logic_vector(5 downto 0);


        -----------------------------------------------------------------------
        -- Raw receiver activity
        -----------------------------------------------------------------------

        -- At least one Data/Strobe transition has been detected.
        dbg_gotbit_i            : in  std_logic;

        -- At least one valid NULL has been decoded.
        dbg_gotnull_i           : in  std_logic;

        -- One-clock pulse when an FCT is decoded.
        dbg_gotfct_i            : in  std_logic;

        -- One-clock pulse when an N-Char is decoded.
        dbg_rxchar_i            : in  std_logic;

        -- Flag/data associated with dbg_rxchar_i.
        dbg_rxflag_i            : in  std_logic;
        dbg_rxdata_i            : in  std_logic_vector(7 downto 0);


        -----------------------------------------------------------------------
        -- Transmitter / flow-control activity
        -----------------------------------------------------------------------

        -- Internal request to transmit another FCT.
        dbg_xmit_fct_in_i       : in  std_logic;

        -- One-clock acknowledgements from the transmitter.
        dbg_fctack_i            : in  std_logic;
        dbg_txack_i             : in  std_logic;


        -----------------------------------------------------------------------
        -- Raw receiver errors
        --
        -- These signals are observed before the normal Run-state filtering.
        -----------------------------------------------------------------------
        dbg_errdisc_raw_i       : in  std_logic;
        dbg_errpar_raw_i        : in  std_logic;
        dbg_erresc_raw_i        : in  std_logic;


        -----------------------------------------------------------------------
        -- Credit-error information
        -----------------------------------------------------------------------

        -- Existing SpaceWire Light credit-error indication.
        dbg_err_credit_i        : in  std_logic;

        -- Exact credit-error causes added to spwlink:
        --
        -- dbg_credit_fct_i:
        --   FCT received while TX credit was already above 48.
        --
        -- dbg_credit_nchar_i:
        --   N-Char received while RX credit was zero.
        -----------------------------------------------------------------------
        dbg_credit_fct_i        : in  std_logic;
        dbg_credit_nchar_i      : in  std_logic;


        -----------------------------------------------------------------------
        -- Physical receive-side SpaceWire signals
        --
        -- These are sampled using clk_i only for diagnostic transition counts.
        -- They are not used to drive any SpaceWire protocol function.
        -----------------------------------------------------------------------
        spw_data_in_i           : in  std_logic;
        spw_strobe_in_i         : in  std_logic;


        -----------------------------------------------------------------------
        -- Debug register words
        --
        -- These 32-bit words will later be connected to the APB wrapper.
        -----------------------------------------------------------------------

        debug_live_o            : out std_logic_vector(31 downto 0);

        debug_snapshot_o        : out std_logic_vector(31 downto 0);

        debug_snapshot_aux_o    : out std_logic_vector(31 downto 0);

        debug_events_o          : out std_logic_vector(31 downto 0);

        debug_data_edges_o      : out std_logic_vector(31 downto 0);

        debug_strobe_edges_o    : out std_logic_vector(31 downto 0)

    );

end entity spacewire_debug_monitor;


architecture rtl of spacewire_debug_monitor is


    ---------------------------------------------------------------------------
    -- Live debug word
    ---------------------------------------------------------------------------
    signal live_word_s:
        std_logic_vector(31 downto 0);


    ---------------------------------------------------------------------------
    -- Frozen first-fault snapshot
    ---------------------------------------------------------------------------
    signal snapshot_reg:
        std_logic_vector(31 downto 0) := (others => '0');

    signal snapshot_aux_reg:
        std_logic_vector(31 downto 0) := (others => '0');

    signal snapshot_valid_reg:
        std_logic := '0';


    ---------------------------------------------------------------------------
    -- Sticky event register
    ---------------------------------------------------------------------------
    signal events_reg:
        std_logic_vector(31 downto 0) := (others => '0');


    ---------------------------------------------------------------------------
    -- Physical input transition counters
    ---------------------------------------------------------------------------
    signal data_edges_reg:
        unsigned(31 downto 0) := (others => '0');

    signal strobe_edges_reg:
        unsigned(31 downto 0) := (others => '0');


    ---------------------------------------------------------------------------
    -- Previous sampled Data/Strobe values
    ---------------------------------------------------------------------------
    signal previous_data_reg:
        std_logic := '0';

    signal previous_strobe_reg:
        std_logic := '0';

    signal sample_valid_reg:
        std_logic := '0';


    ---------------------------------------------------------------------------
    -- Combined first-fault trigger
    ---------------------------------------------------------------------------
    signal fault_detected_s:
        std_logic;


begin


    ---------------------------------------------------------------------------
    -- Fault trigger
    --
    -- The monitor freezes the FIRST one of these conditions after a clear:
    --
    --   raw disconnect
    --   raw parity error
    --   raw escape error
    --   excessive received FCT credit
    --   N-Char received without RX credit
    --   generic registered credit-error indication (fallback)
    ---------------------------------------------------------------------------
    fault_detected_s <=
        dbg_errdisc_raw_i or
        dbg_errpar_raw_i or
        dbg_erresc_raw_i or
        dbg_credit_fct_i or
        dbg_credit_nchar_i or
        dbg_err_credit_i;


    ---------------------------------------------------------------------------
    -- Live debug word
    --
    -- Bit layout:
    --
    --  2:0   FSM state
    --  8:3   TX credit
    -- 14:9   RX credit
    -- 20:15  RX room
    --
    -- 21     gotbit
    -- 22     gotnull
    -- 23     gotfct
    -- 24     rxchar
    -- 25     rxflag
    -- 26     request to send FCT
    -- 27     FCT transmit acknowledge
    -- 28     N-Char transmit acknowledge
    -- 29     raw disconnect
    -- 30     raw parity error
    -- 31     raw escape error
    ---------------------------------------------------------------------------
    process (
        dbg_state_i,
        dbg_tx_credit_i,
        dbg_rx_credit_i,
        dbg_rxroom_i,
        dbg_gotbit_i,
        dbg_gotnull_i,
        dbg_gotfct_i,
        dbg_rxchar_i,
        dbg_rxflag_i,
        dbg_xmit_fct_in_i,
        dbg_fctack_i,
        dbg_txack_i,
        dbg_errdisc_raw_i,
        dbg_errpar_raw_i,
        dbg_erresc_raw_i
    ) is

        variable value_v:
            std_logic_vector(31 downto 0);

    begin

        value_v := (others => '0');

        value_v(2 downto 0) :=
            dbg_state_i;

        value_v(8 downto 3) :=
            dbg_tx_credit_i;

        value_v(14 downto 9) :=
            dbg_rx_credit_i;

        value_v(20 downto 15) :=
            dbg_rxroom_i;

        value_v(21) :=
            dbg_gotbit_i;

        value_v(22) :=
            dbg_gotnull_i;

        value_v(23) :=
            dbg_gotfct_i;

        value_v(24) :=
            dbg_rxchar_i;

        value_v(25) :=
            dbg_rxflag_i;

        value_v(26) :=
            dbg_xmit_fct_in_i;

        value_v(27) :=
            dbg_fctack_i;

        value_v(28) :=
            dbg_txack_i;

        value_v(29) :=
            dbg_errdisc_raw_i;

        value_v(30) :=
            dbg_errpar_raw_i;

        value_v(31) :=
            dbg_erresc_raw_i;

        live_word_s <=
            value_v;

    end process;


    ---------------------------------------------------------------------------
    -- Debug state capture
    ---------------------------------------------------------------------------
    process (clk_i) is

        variable snapshot_v:
            std_logic_vector(31 downto 0);

        variable snapshot_aux_v:
            std_logic_vector(31 downto 0);

        variable fault_code_v:
            std_logic_vector(2 downto 0);

    begin

        if rising_edge(clk_i) then


            -------------------------------------------------------------------
            -- Complete monitor reset
            -------------------------------------------------------------------
            if rst_i = '1' then

                snapshot_reg <=
                    (others => '0');

                snapshot_aux_reg <=
                    (others => '0');

                snapshot_valid_reg <=
                    '0';

                events_reg <=
                    (others => '0');

                data_edges_reg <=
                    (others => '0');

                strobe_edges_reg <=
                    (others => '0');

                previous_data_reg <=
                    '0';

                previous_strobe_reg <=
                    '0';

                sample_valid_reg <=
                    '0';


            -------------------------------------------------------------------
            -- Software-requested monitor clear
            -------------------------------------------------------------------
            elsif debug_clear_i = '1' then

                snapshot_reg <=
                    (others => '0');

                snapshot_aux_reg <=
                    (others => '0');

                snapshot_valid_reg <=
                    '0';

                events_reg <=
                    (others => '0');

                data_edges_reg <=
                    (others => '0');

                strobe_edges_reg <=
                    (others => '0');

                -- Start the next transition measurement from the current
                -- physical line levels. This avoids counting the clear itself
                -- as an input transition.
                previous_data_reg <=
                    spw_data_in_i;

                previous_strobe_reg <=
                    spw_strobe_in_i;

                sample_valid_reg <=
                    '1';


            else


                ----------------------------------------------------------------
                -- Sample physical Data/Strobe transitions
                ----------------------------------------------------------------
                if sample_valid_reg = '0' then

                    previous_data_reg <=
                        spw_data_in_i;

                    previous_strobe_reg <=
                        spw_strobe_in_i;

                    sample_valid_reg <=
                        '1';

                else

                    ------------------------------------------------------------
                    -- Data transition
                    ------------------------------------------------------------
                    if spw_data_in_i /= previous_data_reg then

                        -- Saturating counter.
                        if data_edges_reg /= x"FFFFFFFF" then
                            data_edges_reg <=
                                data_edges_reg + 1;
                        end if;

                        events_reg(16) <=
                            '1';

                    end if;


                    ------------------------------------------------------------
                    -- Strobe transition
                    ------------------------------------------------------------
                    if spw_strobe_in_i /= previous_strobe_reg then

                        -- Saturating counter.
                        if strobe_edges_reg /= x"FFFFFFFF" then
                            strobe_edges_reg <=
                                strobe_edges_reg + 1;
                        end if;

                        events_reg(17) <=
                            '1';

                    end if;


                    ------------------------------------------------------------
                    -- Remember current sampled physical values
                    ------------------------------------------------------------
                    previous_data_reg <=
                        spw_data_in_i;

                    previous_strobe_reg <=
                        spw_strobe_in_i;

                end if;


                ----------------------------------------------------------------
                -- Sticky receiver/transmitter events
                ----------------------------------------------------------------

                if dbg_gotbit_i = '1' then
                    events_reg(0) <= '1';
                end if;


                if dbg_gotnull_i = '1' then
                    events_reg(1) <= '1';
                end if;


                if dbg_gotfct_i = '1' then
                    events_reg(2) <= '1';
                end if;


                if dbg_rxchar_i = '1' then

                    events_reg(3) <=
                        '1';

                    -- Keep the most recently decoded N-Char.
                    events_reg(18) <=
                        dbg_rxflag_i;

                    events_reg(26 downto 19) <=
                        dbg_rxdata_i;

                end if;


                if dbg_fctack_i = '1' then
                    events_reg(4) <= '1';
                end if;


                if dbg_txack_i = '1' then
                    events_reg(5) <= '1';
                end if;


                ----------------------------------------------------------------
                -- Sticky error events
                ----------------------------------------------------------------

                if dbg_errdisc_raw_i = '1' then
                    events_reg(6) <= '1';
                end if;


                if dbg_errpar_raw_i = '1' then
                    events_reg(7) <= '1';
                end if;


                if dbg_erresc_raw_i = '1' then
                    events_reg(8) <= '1';
                end if;


                if dbg_credit_fct_i = '1' then
                    events_reg(9) <= '1';
                end if;


                if dbg_credit_nchar_i = '1' then
                    events_reg(10) <= '1';
                end if;


                if dbg_err_credit_i = '1' then
                    events_reg(11) <= '1';
                end if;


                ----------------------------------------------------------------
                -- Record which important link states were reached
                ----------------------------------------------------------------

                if dbg_state_i = "011" then
                    -- Started
                    events_reg(13) <= '1';
                end if;


                if dbg_state_i = "100" then
                    -- Connecting
                    events_reg(14) <= '1';
                end if;


                if dbg_state_i = "101" then
                    -- Run
                    events_reg(15) <= '1';
                end if;


                ----------------------------------------------------------------
                -- Freeze first fault
                ----------------------------------------------------------------
                if
                    (fault_detected_s = '1') and
                    (snapshot_valid_reg = '0')
                then

                    ------------------------------------------------------------
                    -- Fault code
                    --
                    -- 000 = no fault
                    -- 001 = raw disconnect
                    -- 010 = raw parity error
                    -- 011 = raw escape error
                    -- 100 = excessive FCT credit
                    -- 101 = N-Char received with zero RX credit
                    -- 110 = generic registered credit error
                    -- 111 = reserved
                    --
                    -- Credit cause indications get priority because they tell
                    -- us the exact reason for the credit error.
                    ------------------------------------------------------------
                    if dbg_credit_nchar_i = '1' then

                        fault_code_v := "101";

                    elsif dbg_credit_fct_i = '1' then

                        fault_code_v := "100";

                    elsif dbg_errpar_raw_i = '1' then

                        fault_code_v := "010";

                    elsif dbg_erresc_raw_i = '1' then

                        fault_code_v := "011";

                    elsif dbg_errdisc_raw_i = '1' then

                        fault_code_v := "001";

                    elsif dbg_err_credit_i = '1' then

                        fault_code_v := "110";

                    else

                        fault_code_v := "000";

                    end if;


                    ------------------------------------------------------------
                    -- SNAPSHOT
                    --
                    --  2:0   FSM state
                    --  8:3   TX credit
                    -- 14:9   RX credit
                    -- 20:15  RX room
                    -- 28:21  receiver data
                    -- 31:29  fault code
                    ------------------------------------------------------------
                    snapshot_v :=
                        (others => '0');

                    snapshot_v(2 downto 0) :=
                        dbg_state_i;

                    snapshot_v(8 downto 3) :=
                        dbg_tx_credit_i;

                    snapshot_v(14 downto 9) :=
                        dbg_rx_credit_i;

                    snapshot_v(20 downto 15) :=
                        dbg_rxroom_i;

                    snapshot_v(28 downto 21) :=
                        dbg_rxdata_i;

                    snapshot_v(31 downto 29) :=
                        fault_code_v;


                    ------------------------------------------------------------
                    -- SNAPSHOT AUX
                    --
                    --  0     gotbit
                    --  1     gotnull
                    --  2     gotfct
                    --  3     rxchar
                    --  4     rxflag
                    --  5     request to send FCT
                    --  6     FCT acknowledge
                    --  7     TX N-Char acknowledge
                    --  8     raw disconnect
                    --  9     raw parity error
                    -- 10     raw escape error
                    -- 11     excessive-FCT credit cause
                    -- 12     zero-RX-credit N-Char cause
                    -- 13     registered credit error
                    -- 14     physical Data input
                    -- 15     physical Strobe input
                    -- 31:16  reserved
                    ------------------------------------------------------------
                    snapshot_aux_v :=
                        (others => '0');

                    snapshot_aux_v(0) :=
                        dbg_gotbit_i;

                    snapshot_aux_v(1) :=
                        dbg_gotnull_i;

                    snapshot_aux_v(2) :=
                        dbg_gotfct_i;

                    snapshot_aux_v(3) :=
                        dbg_rxchar_i;

                    snapshot_aux_v(4) :=
                        dbg_rxflag_i;

                    snapshot_aux_v(5) :=
                        dbg_xmit_fct_in_i;

                    snapshot_aux_v(6) :=
                        dbg_fctack_i;

                    snapshot_aux_v(7) :=
                        dbg_txack_i;

                    snapshot_aux_v(8) :=
                        dbg_errdisc_raw_i;

                    snapshot_aux_v(9) :=
                        dbg_errpar_raw_i;

                    snapshot_aux_v(10) :=
                        dbg_erresc_raw_i;

                    snapshot_aux_v(11) :=
                        dbg_credit_fct_i;

                    snapshot_aux_v(12) :=
                        dbg_credit_nchar_i;

                    snapshot_aux_v(13) :=
                        dbg_err_credit_i;

                    snapshot_aux_v(14) :=
                        spw_data_in_i;

                    snapshot_aux_v(15) :=
                        spw_strobe_in_i;


                    ------------------------------------------------------------
                    -- Store and freeze
                    ------------------------------------------------------------
                    snapshot_reg <=
                        snapshot_v;

                    snapshot_aux_reg <=
                        snapshot_aux_v;

                    snapshot_valid_reg <=
                        '1';

                    -- Sticky indication that a valid frozen snapshot exists.
                    events_reg(12) <=
                        '1';

                end if;


            end if;

        end if;

    end process;


    ---------------------------------------------------------------------------
    -- Drive output words
    ---------------------------------------------------------------------------

    debug_live_o <=
        live_word_s;

    debug_snapshot_o <=
        snapshot_reg;

    debug_snapshot_aux_o <=
        snapshot_aux_reg;

    debug_events_o <=
        events_reg;

    debug_data_edges_o <=
        std_logic_vector(data_edges_reg);

    debug_strobe_edges_o <=
        std_logic_vector(strobe_edges_reg);


end architecture rtl;
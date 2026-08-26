library ieee;
use ieee.std_logic_1164.all;

-------------------------------------------------------------------------------
-- Camera Command Handler
--
-- Receives command packets directly from the SpaceWire Light "spwstream"
-- receive interface and converts them into configuration/control signals
-- for the mock camera.
--
-- ============================================================================
-- SpaceWire receive interface
-- ============================================================================
--
-- spw_rxvalid_i = '1'
--      rxflag/rxdata contain a valid received SpaceWire character.
--
-- spw_rxflag_i = '0'
--      rxdata contains a normal 8-bit data character.
--
-- spw_rxflag_i = '1'
--      rxdata contains a SpaceWire packet termination character:
--
--          x"00" = EOP
--          x"01" = EEP
--
-- spw_rxread_o = '1'
--      tells SpaceWire Light that this character has been consumed.
--
--
-- ============================================================================
-- Command protocol
-- ============================================================================
--
-- Each command is transmitted as ONE SpaceWire packet.
--
-- ---------------------------------------------------------------------------
-- 0x01 : START_FRAME
--
--      Packet:
--
--          01 EOP
--
--      Generates a one-clock pulse on start_frame_o.
--
--
-- ---------------------------------------------------------------------------
-- 0x02 : ABORT_FRAME
--
--      Packet:
--
--          02 EOP
--
--      Generates a one-clock pulse on abort_frame_o.
--
--
-- ---------------------------------------------------------------------------
-- 0x10 : SET_PATTERN
--
--      Packet:
--
--          10 PP EOP
--
--      PP must be 0x00 ... 0x07.
--
--      PATTERN_SEL mapping used by the Microchip Pattern Generator:
--
--          000 = color boxes (8 x 8 grid)
--          001 = solid red
--          010 = solid green
--          011 = solid blue
--          100 = vertical 8-color bars
--          101 = horizontal 8-color bars
--          110 = horizontal black-to-white gradient
--          111 = vertical black-to-white gradient
--
--
-- ---------------------------------------------------------------------------
-- 0x11 : SET_BAYER
--
--      Packet:
--
--          11 BB EOP
--
--      BB must be 0x00 ... 0x03.
--
--      The two lowest bits are passed directly to BAYER_PATTERN_I.
--
--      NOTE:
--      The current mock camera uses RED_O[7:0], so the Bayer selection does
--      not affect the transmitted image yet. It is included so that the
--      camera interface can later use BAYER_O if desired.
--
--
-- ---------------------------------------------------------------------------
-- 0x12 : CONFIGURE_AND_START
--
--      Packet:
--
--          12 PP BB EOP
--
--      Sets both pattern and Bayer mode and then generates start_frame_o.
--
--      Example:
--
--          12 04 00 EOP
--
--      selects pattern 4 and starts generation of a frame.
--
--
-- ---------------------------------------------------------------------------
-- 0x20 : RESET_CONFIGURATION
--
--      Packet:
--
--          20 EOP
--
--      Restores:
--
--          PATTERN_SEL = 000
--          BAYER       = 00
--
--
-- ---------------------------------------------------------------------------
-- 0x30 : GET_HOUSEKEEPING
--
--      Packet:
--
--          30 EOP
--
--      Generates a one-clock pulse on housekeeping_request_o.
--
--      The command handler only recognizes the request. The housekeeping
--      transmitter is responsible for reading the camera register bank and
--      transmitting the response.
--
--
-- ============================================================================
-- Error handling
-- ============================================================================
--
-- If:
--
--   * an unknown opcode is received,
--   * an argument is outside its allowed range,
--   * too many bytes are received,
--   * EOP arrives before all arguments,
--   * EEP terminates the packet,
--
-- cmd_error_o pulses high for one clock.
--
-- After an invalid packet, characters are discarded until EOP/EEP so that
-- the parser is synchronized again for the next packet.
--
-- cmd_valid_o pulses for one clock whenever a complete valid command has
-- been accepted.
--
-------------------------------------------------------------------------------

entity camera_command_handler is
    port (
        -----------------------------------------------------------------------
        -- Clock and reset
        -----------------------------------------------------------------------
        clk_i     : in std_logic;
        reset_n_i : in std_logic;

        -----------------------------------------------------------------------
        -- SpaceWire Light receive interface
        -----------------------------------------------------------------------
        spw_rxvalid_i : in  std_logic;
        spw_rxflag_i  : in  std_logic;
        spw_rxdata_i  : in  std_logic_vector(7 downto 0);
        spw_rxread_o  : out std_logic;

        -----------------------------------------------------------------------
        -- Pattern Generator configuration
        -----------------------------------------------------------------------
        pattern_sel_o   : out std_logic_vector(2 downto 0);
        bayer_pattern_o : out std_logic_vector(1 downto 0);

        -----------------------------------------------------------------------
        -- Camera/frame control
        --
        -- These are one-clock pulses.
        -----------------------------------------------------------------------
        start_frame_o          : out std_logic;
        abort_frame_o          : out std_logic;
        housekeeping_request_o : out std_logic;

        -----------------------------------------------------------------------
        -- Optional status/debug outputs
        -----------------------------------------------------------------------
        cmd_valid_o : out std_logic;
        cmd_error_o : out std_logic
    );
end entity camera_command_handler;


architecture rtl of camera_command_handler is

    ---------------------------------------------------------------------------
    -- Command opcodes
    ---------------------------------------------------------------------------
    constant OPCODE_START_FRAME  : std_logic_vector(7 downto 0) := x"01";
    constant OPCODE_ABORT_FRAME  : std_logic_vector(7 downto 0) := x"02";
    constant OPCODE_SET_PATTERN  : std_logic_vector(7 downto 0) := x"10";
    constant OPCODE_SET_BAYER    : std_logic_vector(7 downto 0) := x"11";
    constant OPCODE_CONFIG_START : std_logic_vector(7 downto 0) := x"12";
    constant OPCODE_RESET_CONFIG : std_logic_vector(7 downto 0) := x"20";

    constant OPCODE_GET_HOUSEKEEPING :
        std_logic_vector(7 downto 0) := x"30";


    ---------------------------------------------------------------------------
    -- Parser states
    ---------------------------------------------------------------------------
    type parser_state_t is (
        WAIT_OPCODE,
        WAIT_PATTERN,
        WAIT_BAYER,
        WAIT_EOP,
        DISCARD_PACKET
    );

    signal state : parser_state_t := WAIT_OPCODE;


    ---------------------------------------------------------------------------
    -- Command currently being received
    ---------------------------------------------------------------------------
    type command_t is (
        CMD_NONE,
        CMD_START_FRAME,
        CMD_ABORT_FRAME,
        CMD_SET_PATTERN,
        CMD_SET_BAYER,
        CMD_CONFIG_START,
        CMD_RESET_CONFIG,
        CMD_GET_HOUSEKEEPING
    );

    signal pending_command : command_t := CMD_NONE;


    ---------------------------------------------------------------------------
    -- Camera configuration registers
    ---------------------------------------------------------------------------
    signal pattern_sel_reg   : std_logic_vector(2 downto 0) := "000";
    signal bayer_pattern_reg : std_logic_vector(1 downto 0) := "00";


    ---------------------------------------------------------------------------
    -- Temporary values.
    --
    -- Configuration is only committed when a valid EOP is received.
    -- This means a malformed or aborted packet cannot partially change the
    -- camera configuration.
    ---------------------------------------------------------------------------
    signal pending_pattern : std_logic_vector(2 downto 0) := "000";
    signal pending_bayer   : std_logic_vector(1 downto 0) := "00";

begin

    ---------------------------------------------------------------------------
    -- Output current configuration
    ---------------------------------------------------------------------------
    pattern_sel_o   <= pattern_sel_reg;
    bayer_pattern_o <= bayer_pattern_reg;


    ---------------------------------------------------------------------------
    -- We can always consume SpaceWire RX characters.
    --
    -- SpaceWire Light only removes a character when BOTH rxvalid and rxread
    -- are high, therefore leaving rxread high is safe for this simple parser.
    ---------------------------------------------------------------------------
    spw_rxread_o <= reset_n_i;


    ---------------------------------------------------------------------------
    -- Command parser
    ---------------------------------------------------------------------------
    process (clk_i, reset_n_i)
    begin

        if reset_n_i = '0' then

            state           <= WAIT_OPCODE;
            pending_command <= CMD_NONE;

            pattern_sel_reg   <= "000";
            bayer_pattern_reg <= "00";

            pending_pattern <= "000";
            pending_bayer   <= "00";

            start_frame_o          <= '0';
            abort_frame_o          <= '0';
            housekeeping_request_o <= '0';

            cmd_valid_o <= '0';
            cmd_error_o <= '0';


        elsif rising_edge(clk_i) then

            -------------------------------------------------------------------
            -- Pulse outputs are low by default.
            -------------------------------------------------------------------
            start_frame_o          <= '0';
            abort_frame_o          <= '0';
            housekeeping_request_o <= '0';

            cmd_valid_o <= '0';
            cmd_error_o <= '0';


            -------------------------------------------------------------------
            -- Only process a character when SpaceWire Light says it is valid.
            -------------------------------------------------------------------
            if spw_rxvalid_i = '1' then

                ----------------------------------------------------------------
                -- CONTROL CHARACTER
                --
                -- rxflag = 1:
                --
                --      rxdata = 00 -> EOP
                --      rxdata = 01 -> EEP
                ----------------------------------------------------------------
                if spw_rxflag_i = '1' then

                    ------------------------------------------------------------
                    -- EOP
                    ------------------------------------------------------------
                    if spw_rxdata_i = x"00" then

                        case state is

                            ----------------------------------------------------
                            -- Empty packets are simply ignored.
                            ----------------------------------------------------
                            when WAIT_OPCODE =>
                                null;


                            ----------------------------------------------------
                            -- We have received the expected number of bytes.
                            -- Commit the command now.
                            ----------------------------------------------------
                            when WAIT_EOP =>

                                case pending_command is

                                    when CMD_START_FRAME =>

                                        start_frame_o <= '1';
                                        cmd_valid_o   <= '1';


                                    when CMD_ABORT_FRAME =>

                                        abort_frame_o <= '1';
                                        cmd_valid_o   <= '1';


                                    when CMD_SET_PATTERN =>

                                        pattern_sel_reg <= pending_pattern;
                                        cmd_valid_o      <= '1';


                                    when CMD_SET_BAYER =>

                                        bayer_pattern_reg <= pending_bayer;
                                        cmd_valid_o        <= '1';


                                    when CMD_CONFIG_START =>

                                        pattern_sel_reg   <= pending_pattern;
                                        bayer_pattern_reg <= pending_bayer;

                                        start_frame_o <= '1';
                                        cmd_valid_o   <= '1';


                                    when CMD_RESET_CONFIG =>

                                        pattern_sel_reg   <= "000";
                                        bayer_pattern_reg <= "00";

                                        cmd_valid_o <= '1';


                                    when CMD_GET_HOUSEKEEPING =>

                                        housekeeping_request_o <= '1';
                                        cmd_valid_o             <= '1';


                                    when others =>

                                        cmd_error_o <= '1';

                                end case;


                            ----------------------------------------------------
                            -- EOP arrived before all expected arguments.
                            ----------------------------------------------------
                            when WAIT_PATTERN |
                                 WAIT_BAYER =>

                                cmd_error_o <= '1';


                            ----------------------------------------------------
                            -- Invalid packet has now ended.
                            -- We are synchronized again.
                            ----------------------------------------------------
                            when DISCARD_PACKET =>
                                null;

                        end case;


                        --------------------------------------------------------
                        -- Every EOP returns the parser to the beginning of a
                        -- new command packet.
                        --------------------------------------------------------
                        state           <= WAIT_OPCODE;
                        pending_command <= CMD_NONE;


                    ------------------------------------------------------------
                    -- EEP or another unexpected control character
                    ------------------------------------------------------------
                    else

                        --------------------------------------------------------
                        -- An EEP indicates that the packet terminated with
                        -- an error. Do NOT apply any pending configuration.
                        --------------------------------------------------------
                        cmd_error_o <= '1';

                        state           <= WAIT_OPCODE;
                        pending_command <= CMD_NONE;

                    end if;


                ----------------------------------------------------------------
                -- NORMAL DATA CHARACTER
                ----------------------------------------------------------------
                else

                    case state is

                        --------------------------------------------------------
                        -- First byte of every packet is the command opcode.
                        --------------------------------------------------------
                        when WAIT_OPCODE =>

                            case spw_rxdata_i is

                                when OPCODE_START_FRAME =>

                                    pending_command <= CMD_START_FRAME;
                                    state           <= WAIT_EOP;


                                when OPCODE_ABORT_FRAME =>

                                    pending_command <= CMD_ABORT_FRAME;
                                    state           <= WAIT_EOP;


                                when OPCODE_SET_PATTERN =>

                                    pending_command <= CMD_SET_PATTERN;
                                    state           <= WAIT_PATTERN;


                                when OPCODE_SET_BAYER =>

                                    pending_command <= CMD_SET_BAYER;
                                    state           <= WAIT_BAYER;


                                when OPCODE_CONFIG_START =>

                                    pending_command <= CMD_CONFIG_START;
                                    state           <= WAIT_PATTERN;


                                when OPCODE_RESET_CONFIG =>

                                    pending_command <= CMD_RESET_CONFIG;
                                    state           <= WAIT_EOP;


                                when OPCODE_GET_HOUSEKEEPING =>

                                    pending_command <= CMD_GET_HOUSEKEEPING;
                                    state           <= WAIT_EOP;


                                when others =>

                                    ------------------------------------------------
                                    -- Unknown opcode.
                                    -- Drop everything until packet termination.
                                    ------------------------------------------------
                                    cmd_error_o <= '1';
                                    state       <= DISCARD_PACKET;

                            end case;


                        --------------------------------------------------------
                        -- Pattern argument
                        --------------------------------------------------------
                        when WAIT_PATTERN =>

                            ----------------------------------------------------
                            -- Only values 0..7 are legal.
                            ----------------------------------------------------
                            if spw_rxdata_i(7 downto 3) = "00000" then

                                pending_pattern <= spw_rxdata_i(2 downto 0);

                                if pending_command = CMD_CONFIG_START then
                                    state <= WAIT_BAYER;
                                else
                                    state <= WAIT_EOP;
                                end if;

                            else

                                cmd_error_o <= '1';
                                state       <= DISCARD_PACKET;

                            end if;


                        --------------------------------------------------------
                        -- Bayer argument
                        --------------------------------------------------------
                        when WAIT_BAYER =>

                            ----------------------------------------------------
                            -- Only values 0..3 are legal.
                            ----------------------------------------------------
                            if spw_rxdata_i(7 downto 2) = "000000" then

                                pending_bayer <= spw_rxdata_i(1 downto 0);
                                state         <= WAIT_EOP;

                            else

                                cmd_error_o <= '1';
                                state       <= DISCARD_PACKET;

                            end if;


                        --------------------------------------------------------
                        -- We already have a complete command and are waiting
                        -- for EOP. Receiving another byte means the packet is
                        -- too long.
                        --------------------------------------------------------
                        when WAIT_EOP =>

                            cmd_error_o <= '1';
                            state       <= DISCARD_PACKET;


                        --------------------------------------------------------
                        -- Invalid packet:
                        -- ignore bytes until EOP/EEP.
                        --------------------------------------------------------
                        when DISCARD_PACKET =>

                            null;

                    end case;

                end if;

            end if;

        end if;

    end process;

end architecture rtl;
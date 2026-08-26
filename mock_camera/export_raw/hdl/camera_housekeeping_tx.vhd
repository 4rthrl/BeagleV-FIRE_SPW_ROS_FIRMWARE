library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


-------------------------------------------------------------------------------
-- Camera Housekeeping SpaceWire Transmitter
--
-- A GET_HOUSEKEEPING request is latched internally. Transmission only starts
-- after tx_grant_i is asserted by the SpaceWire TX arbiter.
--
-- Packet format:
--
--      Byte 0 : x"C1"   Mock camera response marker
--      Byte 1 : x"F0"   Housekeeping response
--      Byte 2 : x"00"   Reserved
--      Byte 3 : x"40"   Number of 32-bit register words = 64
--
--      Byte 4 ... 259:
--
--          64 x 32-bit register values
--
--          addresses:
--
--              0x00
--              0x04
--              ...
--              0xFC
--
--          Each register is transmitted big-endian:
--
--              bits 31:24
--              bits 23:16
--              bits 15:8
--              bits 7:0
--
--      EOP
--
-- Total data bytes:
--
--      4 + (64 * 4) = 260 bytes
--
-- 260 is a multiple of four.
--
-- EOP is a SpaceWire control character and is not included in the byte count.
-------------------------------------------------------------------------------

entity camera_housekeeping_tx is
    port (
        -----------------------------------------------------------------------
        -- Clock and reset
        -----------------------------------------------------------------------
        clk_i     : in std_logic;
        reset_n_i : in std_logic;

        -----------------------------------------------------------------------
        -- Request from camera command handler
        -----------------------------------------------------------------------
        request_i : in std_logic;

        -----------------------------------------------------------------------
        -- TX arbitration
        --
        -- Transmission may only begin when tx_grant_i = '1'.
        -- Once a packet has started, the arbiter must keep the grant until
        -- done_o pulses.
        -----------------------------------------------------------------------
        tx_grant_i : in std_logic;

        -----------------------------------------------------------------------
        -- Camera register bank read interface
        -----------------------------------------------------------------------
        read_address_o : out std_logic_vector(7 downto 0);
        read_data_i    : in  std_logic_vector(31 downto 0);

        -----------------------------------------------------------------------
        -- SpaceWire Light TX interface
        -----------------------------------------------------------------------
        spw_txrdy_i   : in  std_logic;
        spw_txwrite_o : out std_logic;
        spw_txflag_o  : out std_logic;
        spw_txdata_o  : out std_logic_vector(7 downto 0);

        -----------------------------------------------------------------------
        -- Status towards TX arbiter
        -----------------------------------------------------------------------
        pending_o : out std_logic;
        busy_o    : out std_logic;
        done_o    : out std_logic
    );
end entity camera_housekeeping_tx;


architecture rtl of camera_housekeeping_tx is

    ---------------------------------------------------------------------------
    -- State machine
    ---------------------------------------------------------------------------
    type state_t is (
        WAIT_FOR_GRANT,
        SEND_HEADER,
        SEND_REGISTER_DATA,
        SEND_EOP
    );

    signal state : state_t;


    ---------------------------------------------------------------------------
    -- Pending request
    --
    -- This prevents the one-clock request pulse from being lost while an image
    -- packet owns the SpaceWire transmitter.
    ---------------------------------------------------------------------------
    signal pending_reg : std_logic;


    ---------------------------------------------------------------------------
    -- Header byte index: 0 ... 3
    ---------------------------------------------------------------------------
    signal header_index : integer range 0 to 3;


    ---------------------------------------------------------------------------
    -- Register index:
    --
    --      0  -> address 0x00
    --      1  -> address 0x04
    --      ...
    --      63 -> address 0xFC
    ---------------------------------------------------------------------------
    signal register_index : integer range 0 to 63;


    ---------------------------------------------------------------------------
    -- Byte within one 32-bit register.
    --
    -- Big-endian:
    --
    --      0 = bits 31:24
    --      1 = bits 23:16
    --      2 = bits 15:8
    --      3 = bits 7:0
    ---------------------------------------------------------------------------
    signal register_byte_index : integer range 0 to 3;


    ---------------------------------------------------------------------------
    -- Completion pulse
    ---------------------------------------------------------------------------
    signal done_reg : std_logic;

begin


    ---------------------------------------------------------------------------
    -- Housekeeping packet size is fixed and must remain 32-bit aligned.
    ---------------------------------------------------------------------------
    assert ((4 + (64 * 4)) mod 4) = 0
        report "camera_housekeeping_tx: packet data size must be a multiple of 4 bytes"
        severity failure;


    ---------------------------------------------------------------------------
    -- Status
    ---------------------------------------------------------------------------
    pending_o <= pending_reg;

    busy_o <= '1'
        when state /= WAIT_FOR_GRANT
        else '0';

    done_o <= done_reg;


    ---------------------------------------------------------------------------
    -- Register address
    --
    -- Convert the 0..63 word index to the IP-XACT byte address:
    --
    --      address = register_index * 4
    ---------------------------------------------------------------------------
    read_address_o <= std_logic_vector(
        to_unsigned(register_index * 4, 8)
    );


    ---------------------------------------------------------------------------
    -- SpaceWire TX combinational outputs
    ---------------------------------------------------------------------------
    process (
        state,
        header_index,
        register_byte_index,
        read_data_i
    )
    begin

        -----------------------------------------------------------------------
        -- Default: nothing to transmit.
        -----------------------------------------------------------------------
        spw_txwrite_o <= '0';
        spw_txflag_o  <= '0';
        spw_txdata_o  <= (others => '0');


        case state is

            -------------------------------------------------------------------
            -- Four-byte housekeeping header
            -------------------------------------------------------------------
            when SEND_HEADER =>

                spw_txwrite_o <= '1';
                spw_txflag_o  <= '0';

                case header_index is

                    when 0 =>
                        spw_txdata_o <= x"C1";

                    when 1 =>
                        spw_txdata_o <= x"F0";

                    when 2 =>
                        spw_txdata_o <= x"00";

                    when 3 =>
                        -- 64 32-bit register words
                        spw_txdata_o <= x"40";

                    when others =>
                        spw_txdata_o <= (others => '0');

                end case;


            -------------------------------------------------------------------
            -- 32-bit register data
            -------------------------------------------------------------------
            when SEND_REGISTER_DATA =>

                spw_txwrite_o <= '1';
                spw_txflag_o  <= '0';

                case register_byte_index is

                    when 0 =>
                        spw_txdata_o <= read_data_i(31 downto 24);

                    when 1 =>
                        spw_txdata_o <= read_data_i(23 downto 16);

                    when 2 =>
                        spw_txdata_o <= read_data_i(15 downto 8);

                    when 3 =>
                        spw_txdata_o <= read_data_i(7 downto 0);

                    when others =>
                        spw_txdata_o <= (others => '0');

                end case;


            -------------------------------------------------------------------
            -- Successful packet termination
            -------------------------------------------------------------------
            when SEND_EOP =>

                spw_txwrite_o <= '1';
                spw_txflag_o  <= '1';
                spw_txdata_o  <= x"00";


            when others =>

                null;

        end case;

    end process;


    ---------------------------------------------------------------------------
    -- Main controller
    ---------------------------------------------------------------------------
    process (clk_i, reset_n_i)
    begin

        if reset_n_i = '0' then

            state <= WAIT_FOR_GRANT;

            pending_reg <= '0';

            header_index        <= 0;
            register_index      <= 0;
            register_byte_index <= 0;

            done_reg <= '0';


        elsif rising_edge(clk_i) then

            -------------------------------------------------------------------
            -- One-clock pulse by default.
            -------------------------------------------------------------------
            done_reg <= '0';


            -------------------------------------------------------------------
            -- Latch every housekeeping request.
            --
            -- This is a one-entry pending queue. If another request arrives
            -- while one response is active, it remains pending and another
            -- packet will be transmitted afterwards.
            -------------------------------------------------------------------
            if request_i = '1' then
                pending_reg <= '1';
            end if;


            case state is

                ---------------------------------------------------------------
                -- Wait until there is both:
                --
                --      * a pending request
                --      * permission from the TX arbiter
                ---------------------------------------------------------------
                when WAIT_FOR_GRANT =>

                    header_index        <= 0;
                    register_index      <= 0;
                    register_byte_index <= 0;

                    if pending_reg = '1' and
                       tx_grant_i = '1' then

                        pending_reg <= '0';
                        state       <= SEND_HEADER;

                    end if;


                ---------------------------------------------------------------
                -- Send the four-byte header.
                ---------------------------------------------------------------
                when SEND_HEADER =>

                    if spw_txrdy_i = '1' then

                        if header_index = 3 then

                            header_index        <= 0;
                            register_index      <= 0;
                            register_byte_index <= 0;

                            state <= SEND_REGISTER_DATA;

                        else

                            header_index <= header_index + 1;

                        end if;

                    end if;


                ---------------------------------------------------------------
                -- Send all 64 registers as complete 32-bit words.
                ---------------------------------------------------------------
                when SEND_REGISTER_DATA =>

                    if spw_txrdy_i = '1' then

                        if register_byte_index = 3 then

                            register_byte_index <= 0;

                            if register_index = 63 then

                                state <= SEND_EOP;

                            else

                                register_index <= register_index + 1;

                            end if;

                        else

                            register_byte_index <=
                                register_byte_index + 1;

                        end if;

                    end if;


                ---------------------------------------------------------------
                -- Send EOP and release the transmitter.
                ---------------------------------------------------------------
                when SEND_EOP =>

                    if spw_txrdy_i = '1' then

                        state <= WAIT_FOR_GRANT;

                        header_index        <= 0;
                        register_index      <= 0;
                        register_byte_index <= 0;

                        done_reg <= '1';

                    end if;


                ---------------------------------------------------------------
                -- Safety fallback
                ---------------------------------------------------------------
                when others =>

                    state <= WAIT_FOR_GRANT;

                    header_index        <= 0;
                    register_index      <= 0;
                    register_byte_index <= 0;

            end case;

        end if;

    end process;

end architecture rtl;
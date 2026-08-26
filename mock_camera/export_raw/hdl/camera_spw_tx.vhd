library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-------------------------------------------------------------------------------
-- Camera SpaceWire Transmitter
--
-- Receives 8-bit RED, GREEN and BLUE samples from the Test Pattern Generator
-- and sends one complete RGB888 image as a SpaceWire packet.
--
-- Current image format:
--
--      64 x 64 pixels
--      RGB888: 24 bits per pixel
--      Byte order: R, G, B
--
--
-- ============================================================================
-- SpaceWire packet format
-- ============================================================================
--
-- Each generated image is transmitted as:
--
--      Byte 0 : x"C1"   = Mock camera image response
--      Byte 1 : x"02"   = Pixel format: RGB888
--      Byte 2 : width   = 64 = x"40"
--      Byte 3 : height  = 64 = x"40"
--
--      Byte 4 ...
--          Pixel data in row-major RGB888 order:
--
--              line 0 pixel 0: R, G, B
--              line 0 pixel 1: R, G, B
--              ...
--              line 0 pixel 63: R, G, B
--
--              line 1 pixel 0: R, G, B
--              ...
--
--              line 63 pixel 63: R, G, B
--
--      EOP
--
-- Therefore, for a 64 x 64 image:
--
--      4 header bytes
--      12288 pixel bytes (64 x 64 x 3)
--      1 EOP
--
-- The 12288 pixel bytes can be copied directly into a ROS sensor_msgs/Image
-- using encoding "rgb8", height = 64, width = 64 and step = 64 * 3.
--
--
-- ============================================================================
-- Line buffering
-- ============================================================================
--
-- The Pattern Generator can generate pixels much faster than the 10 Mbit/s
-- SpaceWire link can transmit them.
--
-- Therefore this block contains one complete line buffer.
--
-- Operation:
--
--      1. line_ready_o = '1'
--      2. Frame controller starts one image line
--      3. Pattern Generator outputs 64 valid RGB pixels
--      4. RGB pixels are stored in line_buffer
--      5. line_ready_o becomes '0'
--      6. The 64 RGB pixels (192 bytes) are transmitted over SpaceWire
--      7. line_ready_o becomes '1'
--      8. Frame controller may generate the next line
--
--
-- ============================================================================
-- SpaceWire Light TX interface
-- ============================================================================
--
-- spw_txrdy_i = '1'
--      SpaceWire Light can accept another character.
--
-- spw_txwrite_o = '1'
--      A character is available on txflag/txdata.
--
-- spw_txflag_o = '0'
--      txdata contains a normal 8-bit data character.
--
-- spw_txflag_o = '1'
--      txdata contains a packet control character:
--
--          x"00" = EOP
--          x"01" = EEP
--
--
-- ============================================================================
-- Abort handling
-- ============================================================================
--
-- If abort_frame_i is asserted before transmission of the frame has started,
-- the partially captured image is simply discarded.
--
-- If a SpaceWire packet has already started, an EEP is transmitted so that
-- the receiver knows that the frame was aborted.
--
-------------------------------------------------------------------------------

entity camera_spw_tx is

    generic (
        -----------------------------------------------------------------------
        -- Image dimensions
        -----------------------------------------------------------------------
        G_HORIZONTAL_PIXELS : positive := 64;
        G_VERTICAL_LINES    : positive := 64
    );

    port (
        -----------------------------------------------------------------------
        -- Clock and reset
        -----------------------------------------------------------------------
        clk_i     : in std_logic;
        reset_n_i : in std_logic;

        -----------------------------------------------------------------------
        -- Control from frame controller
        --
        -- line_generate_i should be connected to the same signal that drives
        -- DATA_EN_I of the Pattern Generator.
        -----------------------------------------------------------------------
        line_generate_i : in std_logic;
        abort_frame_i   : in std_logic;

        -----------------------------------------------------------------------
        -- Pattern Generator output
        --
        -- Connect:
        --   RED_O[7:0]   -> pixel_red_i
        --   GREEN_O[7:0] -> pixel_green_i
        --   BLUE_O[7:0]  -> pixel_blue_i
        -----------------------------------------------------------------------
        pixel_red_i   : in std_logic_vector(7 downto 0);
        pixel_green_i : in std_logic_vector(7 downto 0);
        pixel_blue_i  : in std_logic_vector(7 downto 0);
        pixel_valid_i : in std_logic;

        -----------------------------------------------------------------------
        -- Flow control towards camera_frame_controller
        --
        -- '1' means that a new complete image line may be generated.
        -----------------------------------------------------------------------
        line_ready_o : out std_logic;

        -----------------------------------------------------------------------
        -- SpaceWire Light transmit interface
        -----------------------------------------------------------------------
        spw_txrdy_i   : in  std_logic;
        spw_txwrite_o : out std_logic;
        spw_txflag_o  : out std_logic;
        spw_txdata_o  : out std_logic_vector(7 downto 0);

        -----------------------------------------------------------------------
        -- Status
        -----------------------------------------------------------------------
        busy_o       : out std_logic;
        frame_done_o : out std_logic
    );

end entity camera_spw_tx;


architecture rtl of camera_spw_tx is

    ---------------------------------------------------------------------------
    -- One complete image-line buffer.
    --
    -- For the current configuration this is:
    --
    --      64 pixels x 24 bits = 192 bytes
    --
    -- Each entry stores one RGB888 pixel as:
    --
    --      bits 23:16 = RED
    --      bits 15:8  = GREEN
    --      bits 7:0   = BLUE
    ---------------------------------------------------------------------------
    type line_buffer_t is array (
        0 to G_HORIZONTAL_PIXELS - 1
    ) of std_logic_vector(23 downto 0);

    signal line_buffer : line_buffer_t;


    ---------------------------------------------------------------------------
    -- State machine
    ---------------------------------------------------------------------------
    type state_t is (
        WAIT_FOR_LINE,
        CAPTURE_LINE,
        SEND_HEADER,
        SEND_PIXELS,
        SEND_EOP,
        SEND_EEP
    );

    signal state : state_t := WAIT_FOR_LINE;


    ---------------------------------------------------------------------------
    -- Number of valid pixels captured for the current line.
    ---------------------------------------------------------------------------
    signal capture_count :
        integer range 0 to G_HORIZONTAL_PIXELS := 0;


    ---------------------------------------------------------------------------
    -- Index of the pixel currently being transmitted.
    ---------------------------------------------------------------------------
    signal read_index :
        integer range 0 to G_HORIZONTAL_PIXELS - 1 := 0;


    ---------------------------------------------------------------------------
    -- RGB byte currently being transmitted from line_buffer(read_index).
    --
    --      0 = RED
    --      1 = GREEN
    --      2 = BLUE
    ---------------------------------------------------------------------------
    signal channel_index :
        integer range 0 to 2 := 0;


    ---------------------------------------------------------------------------
    -- Current line of the frame.
    --
    -- 0 = first line
    ---------------------------------------------------------------------------
    signal line_index :
        integer range 0 to G_VERTICAL_LINES - 1 := 0;


    ---------------------------------------------------------------------------
    -- Header byte index:
    --
    --      0 -> x"C1"
    --      1 -> x"02" (RGB888)
    --      2 -> width
    --      3 -> height
    ---------------------------------------------------------------------------
    signal header_index : integer range 0 to 3 := 0;


    ---------------------------------------------------------------------------
    -- Indicates that at least one byte of the current SpaceWire image packet
    -- has already been transmitted.
    --
    -- Used so that an aborted active packet can be terminated with EEP.
    ---------------------------------------------------------------------------
    signal packet_open : std_logic := '0';


    ---------------------------------------------------------------------------
    -- Internal frame-done pulse
    ---------------------------------------------------------------------------
    signal frame_done_reg : std_logic := '0';

begin

    ---------------------------------------------------------------------------
    -- The current header stores width and height in one byte.
    ---------------------------------------------------------------------------
    assert G_HORIZONTAL_PIXELS <= 255
        report "camera_spw_tx: horizontal resolution must be <= 255"
        severity failure;

    assert G_VERTICAL_LINES <= 255
        report "camera_spw_tx: vertical resolution must be <= 255"
        severity failure;
        
    ---------------------------------------------------------------------------
    -- All transmitted packet data must contain a multiple of four bytes.
    --
    -- Image packet:
    --      4-byte header
    --      + RGB888 pixel data
    --
    -- EOP/EEP are SpaceWire control characters and are not included.
    ---------------------------------------------------------------------------
    assert ((4 + (G_HORIZONTAL_PIXELS * G_VERTICAL_LINES * 3)) mod 4) = 0
        report "camera_spw_tx: image packet data size must be a multiple of 4 bytes"
        severity failure;


    ---------------------------------------------------------------------------
    -- Downstream flow control
    --
    -- A new line may only start when:
    --
    --      * we are waiting for a line
    --      * the frame controller is not already generating that line
    --
    -- As soon as line_generate_i goes high, line_ready_o goes low. This avoids
    -- accidentally starting another line if the Pattern Generator introduces
    -- a few cycles of output latency.
    ---------------------------------------------------------------------------
    line_ready_o <= '1'
        when (state = WAIT_FOR_LINE and line_generate_i = '0')
        else '0';


    ---------------------------------------------------------------------------
    -- Busy while capturing or transmitting image data.
    ---------------------------------------------------------------------------
    busy_o <= '1'
        when (state /= WAIT_FOR_LINE or packet_open = '1')
        else '0';
        
    frame_done_o <= frame_done_reg;


    ---------------------------------------------------------------------------
    -- SpaceWire TX combinational interface
    ---------------------------------------------------------------------------
    process (
        state,
        header_index,
        read_index,
        channel_index,
        line_buffer
    )
    begin

        -----------------------------------------------------------------------
        -- Default:
        -- no SpaceWire character available.
        -----------------------------------------------------------------------
        spw_txwrite_o <= '0';
        spw_txflag_o  <= '0';
        spw_txdata_o  <= (others => '0');


        case state is

            -------------------------------------------------------------------
            -- Send four-byte image header.
            -------------------------------------------------------------------
            when SEND_HEADER =>

                spw_txwrite_o <= '1';
                spw_txflag_o  <= '0';

                case header_index is

                    when 0 =>
                        ----------------------------------------------------------------
                        -- Mock camera IMAGE response
                        ----------------------------------------------------------------
                        spw_txdata_o <= x"C1";

                    when 1 =>
                        ----------------------------------------------------------------
                        -- Pixel format:
                        -- 0x02 = RGB888, byte order R then G then B
                        ----------------------------------------------------------------
                        spw_txdata_o <= x"02";

                    when 2 =>
                        ----------------------------------------------------------------
                        -- Horizontal image size
                        ----------------------------------------------------------------
                        spw_txdata_o <= std_logic_vector(
                            to_unsigned(G_HORIZONTAL_PIXELS, 8)
                        );

                    when 3 =>
                        ----------------------------------------------------------------
                        -- Vertical image size
                        ----------------------------------------------------------------
                        spw_txdata_o <= std_logic_vector(
                            to_unsigned(G_VERTICAL_LINES, 8)
                        );

                    when others =>
                        spw_txdata_o <= (others => '0');

                end case;


            -------------------------------------------------------------------
            -- Send the buffered pixel line.
            -------------------------------------------------------------------
            when SEND_PIXELS =>

                spw_txwrite_o <= '1';
                spw_txflag_o  <= '0';

                case channel_index is

                    when 0 =>
                        spw_txdata_o <= line_buffer(read_index)(23 downto 16);

                    when 1 =>
                        spw_txdata_o <= line_buffer(read_index)(15 downto 8);

                    when 2 =>
                        spw_txdata_o <= line_buffer(read_index)(7 downto 0);

                    when others =>
                        spw_txdata_o <= (others => '0');

                end case;


            -------------------------------------------------------------------
            -- End of a successfully transmitted image packet.
            -------------------------------------------------------------------
            when SEND_EOP =>

                spw_txwrite_o <= '1';
                spw_txflag_o  <= '1';
                spw_txdata_o  <= x"00";


            -------------------------------------------------------------------
            -- End of an aborted/error image packet.
            -------------------------------------------------------------------
            when SEND_EEP =>

                spw_txwrite_o <= '1';
                spw_txflag_o  <= '1';
                spw_txdata_o  <= x"01";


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

            state <= WAIT_FOR_LINE;

            capture_count <= 0;
            read_index    <= 0;
            channel_index <= 0;
            line_index    <= 0;
            header_index  <= 0;

            packet_open <= '0';

            frame_done_reg <= '0';


        elsif rising_edge(clk_i) then

            -------------------------------------------------------------------
            -- One-clock pulse by default.
            -------------------------------------------------------------------
            frame_done_reg <= '0';


            -------------------------------------------------------------------
            -- ABORT FRAME
            --
            -- If transmission already started, terminate the incomplete packet
            -- with EEP.
            -------------------------------------------------------------------
            if abort_frame_i = '1' then

                capture_count <= 0;
                read_index    <= 0;
                channel_index <= 0;
                line_index    <= 0;
                header_index  <= 0;

                if packet_open = '1' then

                    state <= SEND_EEP;

                else

                    state <= WAIT_FOR_LINE;

                end if;


            else

                case state is

                    -----------------------------------------------------------
                    -- Wait for the frame controller to start generating a line.
                    -----------------------------------------------------------
                    when WAIT_FOR_LINE =>

                        capture_count <= 0;
                        read_index    <= 0;
                        channel_index <= 0;

                        if line_generate_i = '1' then

                            state <= CAPTURE_LINE;

                            ---------------------------------------------------
                            -- It is possible that DATA_VALID is already high
                            -- on the first cycle. Capture that first pixel.
                            ---------------------------------------------------
                            if pixel_valid_i = '1' then

                                line_buffer(0) <=
                                    pixel_red_i &
                                    pixel_green_i &
                                    pixel_blue_i;

                                if G_HORIZONTAL_PIXELS = 1 then

                                    if line_index = 0 then
                                        header_index <= 0;
                                        state        <= SEND_HEADER;
                                    else
                                        state <= SEND_PIXELS;
                                    end if;

                                else

                                    capture_count <= 1;

                                end if;

                            end if;

                        end if;


                    -----------------------------------------------------------
                    -- Capture exactly one complete image line.
                    -----------------------------------------------------------
                    when CAPTURE_LINE =>

                        if pixel_valid_i = '1' then

                            line_buffer(capture_count) <=
                                pixel_red_i &
                                pixel_green_i &
                                pixel_blue_i;

                            ---------------------------------------------------
                            -- Final pixel of the current line.
                            ---------------------------------------------------
                            if capture_count =
                               G_HORIZONTAL_PIXELS - 1 then

                                capture_count <= 0;
                                read_index    <= 0;
                                channel_index <= 0;

                                ------------------------------------------------
                                -- Header is transmitted only before line zero.
                                ------------------------------------------------
                                if line_index = 0 then

                                    header_index <= 0;
                                    state        <= SEND_HEADER;

                                else

                                    state <= SEND_PIXELS;

                                end if;

                            else

                                capture_count <= capture_count + 1;

                            end if;

                        end if;


                    -----------------------------------------------------------
                    -- Send image packet header.
                    -----------------------------------------------------------
                    when SEND_HEADER =>

                        if spw_txrdy_i = '1' then

                            packet_open <= '1';

                            if header_index = 3 then

                                header_index  <= 0;
                                read_index    <= 0;
                                channel_index <= 0;
                                state         <= SEND_PIXELS;

                            else

                                header_index <= header_index + 1;

                            end if;

                        end if;


                    -----------------------------------------------------------
                    -- Send one complete buffered image line.
                    -----------------------------------------------------------
                    when SEND_PIXELS =>

                        if spw_txrdy_i = '1' then

                            packet_open <= '1';

                            ---------------------------------------------------
                            -- Each RGB pixel is transmitted as three bytes:
                            -- RED, then GREEN, then BLUE.
                            ---------------------------------------------------
                            if channel_index < 2 then

                                channel_index <= channel_index + 1;

                            else

                                channel_index <= 0;

                                ------------------------------------------------
                                -- BLUE was the final byte of this pixel.
                                -- Was it also the final pixel of this line?
                                ------------------------------------------------
                                if read_index =
                                   G_HORIZONTAL_PIXELS - 1 then

                                    read_index <= 0;


                                    --------------------------------------------
                                    -- Last line of the complete frame?
                                    --------------------------------------------
                                    if line_index =
                                       G_VERTICAL_LINES - 1 then

                                        state <= SEND_EOP;

                                    else

                                        line_index <= line_index + 1;
                                        state      <= WAIT_FOR_LINE;

                                    end if;

                                else

                                    read_index <= read_index + 1;

                                end if;

                            end if;

                        end if;


                    -----------------------------------------------------------
                    -- Send successful SpaceWire packet termination.
                    -----------------------------------------------------------
                    when SEND_EOP =>

                        if spw_txrdy_i = '1' then

                            state <= WAIT_FOR_LINE;

                            line_index    <= 0;
                            capture_count <= 0;
                            read_index    <= 0;
                            channel_index <= 0;
                            header_index  <= 0;

                            packet_open <= '0';

                            frame_done_reg <= '1';

                        end if;


                    -----------------------------------------------------------
                    -- Send error packet termination after an abort.
                    -----------------------------------------------------------
                    when SEND_EEP =>

                        if spw_txrdy_i = '1' then

                            state <= WAIT_FOR_LINE;

                            line_index    <= 0;
                            capture_count <= 0;
                            read_index    <= 0;
                            channel_index <= 0;
                            header_index  <= 0;

                            packet_open <= '0';

                        end if;


                    -----------------------------------------------------------
                    -- Safety fallback
                    -----------------------------------------------------------
                    when others =>

                        state <= WAIT_FOR_LINE;

                        capture_count <= 0;
                        read_index    <= 0;
                        channel_index <= 0;
                        line_index    <= 0;
                        header_index  <= 0;

                        packet_open <= '0';

                end case;

            end if;

        end if;

    end process;

end architecture rtl;
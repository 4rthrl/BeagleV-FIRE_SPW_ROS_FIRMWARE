library ieee;
use ieee.std_logic_1164.all;

-------------------------------------------------------------------------------
-- Camera Frame Controller
--
-- Generates the timing/control signals required by the Microchip
-- Test Pattern Generator.
--
-- Current mock-camera configuration:
--
--      Horizontal resolution : 64 pixels
--      Vertical resolution   : 64 lines
--      Pixels per clock      : 1
--
--
-- Operation
-- =========
--
-- A one-clock pulse on start_frame_i starts generation of one complete frame.
--
-- For every image line:
--
--      1. Wait until line_ready_i = '1'
--      2. Assert data_en_o for exactly G_HORIZONTAL_PIXELS clock cycles
--      3. Deassert data_en_o for at least one clock cycle
--      4. Continue with the next line when line_ready_i = '1'
--
-- After G_VERTICAL_LINES lines have been generated:
--
--      frame_end_o is asserted for one clock cycle.
--
--
-- line_ready_i
-- ============
--
-- line_ready_i is a handshake from the future image/SpaceWire TX block.
--
--      '1' = downstream logic can accept another complete line
--      '0' = wait before generating the next line
--
-- This allows the Pattern Generator to be paused while SpaceWire transmits
-- the previous line.
--
--
-- abort_frame_i
-- =============
--
-- A one-clock pulse on abort_frame_i immediately stops the current frame
-- and returns the controller to IDLE.
--
-- No frame_end_o pulse is generated when a frame is aborted.
--
-------------------------------------------------------------------------------

entity camera_frame_controller is

    generic (
        -----------------------------------------------------------------------
        -- Number of active pixels in one line
        -----------------------------------------------------------------------
        G_HORIZONTAL_PIXELS : positive := 64;

        -----------------------------------------------------------------------
        -- Number of active lines in one frame
        -----------------------------------------------------------------------
        G_VERTICAL_LINES : positive := 64
    );

    port (
        -----------------------------------------------------------------------
        -- Clock and active-low reset
        -----------------------------------------------------------------------
        clk_i     : in std_logic;
        reset_n_i : in std_logic;

        -----------------------------------------------------------------------
        -- Control from camera_command_handler
        --
        -- Both signals are expected to be one-clock pulses.
        -----------------------------------------------------------------------
        start_frame_i : in std_logic;
        abort_frame_i : in std_logic;

        -----------------------------------------------------------------------
        -- Downstream flow control
        --
        -- High means that the pixel/SpaceWire TX block can accept another
        -- complete image line.
        -----------------------------------------------------------------------
        line_ready_i : in std_logic;

        -----------------------------------------------------------------------
        -- Outputs towards Test Pattern Generator
        -----------------------------------------------------------------------
        data_en_o   : out std_logic;
        frame_end_o : out std_logic;

        -----------------------------------------------------------------------
        -- Status
        -----------------------------------------------------------------------
        frame_active_o : out std_logic
    );

end entity camera_frame_controller;


architecture rtl of camera_frame_controller is

    ---------------------------------------------------------------------------
    -- Controller states
    ---------------------------------------------------------------------------
    type state_t is (
        IDLE,
        WAIT_LINE_READY,
        GENERATE_LINE,
        FRAME_END
    );

    signal state : state_t := IDLE;


    ---------------------------------------------------------------------------
    -- Pixel counter
    --
    -- Counts the number of clock cycles for which DATA_EN is active.
    ---------------------------------------------------------------------------
    signal pixel_count :
        integer range 0 to G_HORIZONTAL_PIXELS - 1 := 0;


    ---------------------------------------------------------------------------
    -- Line counter
    --
    -- 0 represents the first line.
    ---------------------------------------------------------------------------
    signal line_count :
        integer range 0 to G_VERTICAL_LINES - 1 := 0;

begin

    ---------------------------------------------------------------------------
    -- Moore-style outputs
    ---------------------------------------------------------------------------

    ---------------------------------------------------------------------------
    -- DATA_EN is high only while actively generating one line.
    ---------------------------------------------------------------------------
    data_en_o <= '1' when state = GENERATE_LINE else '0';


    ---------------------------------------------------------------------------
    -- FRAME_END is a one-clock pulse after the final line.
    ---------------------------------------------------------------------------
    frame_end_o <= '1' when state = FRAME_END else '0';


    ---------------------------------------------------------------------------
    -- Frame is considered active from reception of START_FRAME until
    -- completion of FRAME_END.
    ---------------------------------------------------------------------------
    frame_active_o <= '0' when state = IDLE else '1';


    ---------------------------------------------------------------------------
    -- Main state machine
    ---------------------------------------------------------------------------
    process (clk_i, reset_n_i)
    begin

        if reset_n_i = '0' then

            state       <= IDLE;
            pixel_count <= 0;
            line_count  <= 0;


        elsif rising_edge(clk_i) then

            -------------------------------------------------------------------
            -- Abort has priority over all normal frame operations.
            -------------------------------------------------------------------
            if abort_frame_i = '1' then

                state       <= IDLE;
                pixel_count <= 0;
                line_count  <= 0;


            else

                case state is

                    -----------------------------------------------------------
                    -- Waiting for a command to generate a frame.
                    -----------------------------------------------------------
                    when IDLE =>

                        pixel_count <= 0;
                        line_count  <= 0;

                        if start_frame_i = '1' then
                            state <= WAIT_LINE_READY;
                        end if;


                    -----------------------------------------------------------
                    -- Wait until the downstream buffer is ready for another
                    -- complete line.
                    -----------------------------------------------------------
                    when WAIT_LINE_READY =>

                        pixel_count <= 0;

                        if line_ready_i = '1' then
                            state <= GENERATE_LINE;
                        end if;


                    -----------------------------------------------------------
                    -- DATA_EN is high in this state.
                    --
                    -- Since Pixels per Clock = 1, one clock corresponds to
                    -- one generated pixel.
                    -----------------------------------------------------------
                    when GENERATE_LINE =>

                        if pixel_count = G_HORIZONTAL_PIXELS - 1 then

                            ---------------------------------------------------
                            -- The final pixel of this line has been generated.
                            ---------------------------------------------------
                            pixel_count <= 0;


                            ---------------------------------------------------
                            -- Was this the final line of the frame?
                            ---------------------------------------------------
                            if line_count = G_VERTICAL_LINES - 1 then

                                state <= FRAME_END;

                            else

                                ------------------------------------------------
                                -- Advance to the next image line.
                                ------------------------------------------------
                                line_count <= line_count + 1;

                                ------------------------------------------------
                                -- DATA_EN will become low when entering
                                -- WAIT_LINE_READY.
                                --
                                -- This creates at least one inactive clock
                                -- between two image lines.
                                ------------------------------------------------
                                state <= WAIT_LINE_READY;

                            end if;

                        else

                            pixel_count <= pixel_count + 1;

                        end if;


                    -----------------------------------------------------------
                    -- FRAME_END is high for exactly this clock period.
                    --
                    -- On the next rising edge the controller returns to IDLE.
                    -----------------------------------------------------------
                    when FRAME_END =>

                        pixel_count <= 0;
                        line_count  <= 0;
                        state       <= IDLE;


                    -----------------------------------------------------------
                    -- Safety fallback
                    -----------------------------------------------------------
                    when others =>

                        state       <= IDLE;
                        pixel_count <= 0;
                        line_count  <= 0;

                end case;

            end if;

        end if;

    end process;

end architecture rtl;
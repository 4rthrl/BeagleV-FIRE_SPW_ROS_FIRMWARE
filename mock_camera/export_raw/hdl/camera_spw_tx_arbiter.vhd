library ieee;
use ieee.std_logic_1164.all;


-------------------------------------------------------------------------------
-- Camera SpaceWire TX Arbiter
--
-- Arbitrates the single SpaceWire Light transmit interface between:
--
--      1. Image transmitter
--      2. Housekeeping transmitter
--
-- Ownership is packet based. Once a source owns the transmitter, ownership
-- cannot change until that source has completed its packet.
--
-- This prevents image and housekeeping bytes from ever being interleaved.
-------------------------------------------------------------------------------

entity camera_spw_tx_arbiter is
    port (
        -----------------------------------------------------------------------
        -- Clock and reset
        -----------------------------------------------------------------------
        clk_i     : in std_logic;
        reset_n_i : in std_logic;

        -----------------------------------------------------------------------
        -- Image transmitter
        -----------------------------------------------------------------------
        image_busy_i : in std_logic;

        image_txwrite_i : in std_logic;
        image_txflag_i  : in std_logic;
        image_txdata_i  : in std_logic_vector(7 downto 0);

        image_txrdy_o : out std_logic;

        -----------------------------------------------------------------------
        -- Housekeeping transmitter
        -----------------------------------------------------------------------
        hk_pending_i : in std_logic;
        hk_done_i    : in std_logic;

        hk_txwrite_i : in std_logic;
        hk_txflag_i  : in std_logic;
        hk_txdata_i  : in std_logic_vector(7 downto 0);

        hk_txrdy_o : out std_logic;
        hk_grant_o : out std_logic;

        -----------------------------------------------------------------------
        -- SpaceWire Light TX interface
        -----------------------------------------------------------------------
        spw_txrdy_i   : in  std_logic;

        spw_txwrite_o : out std_logic;
        spw_txflag_o  : out std_logic;
        spw_txdata_o  : out std_logic_vector(7 downto 0)
    );
end entity camera_spw_tx_arbiter;


architecture rtl of camera_spw_tx_arbiter is

    ---------------------------------------------------------------------------
    -- Current owner of the SpaceWire TX interface.
    ---------------------------------------------------------------------------
    type owner_t is (
        OWNER_NONE,
        OWNER_IMAGE,
        OWNER_HOUSEKEEPING
    );

    signal owner : owner_t;

begin


    ---------------------------------------------------------------------------
    -- TX multiplexer and backpressure routing.
    --
    -- Only the current owner sees spw_txrdy_i.
    -- The non-owner always sees ready = 0 and therefore cannot advance its
    -- transmit state machine.
    ---------------------------------------------------------------------------
    process (
        owner,
        spw_txrdy_i,

        image_txwrite_i,
        image_txflag_i,
        image_txdata_i,

        hk_txwrite_i,
        hk_txflag_i,
        hk_txdata_i
    )
    begin

        -----------------------------------------------------------------------
        -- Default: no source owns the physical transmitter.
        -----------------------------------------------------------------------
        image_txrdy_o <= '0';

        hk_txrdy_o <= '0';
        hk_grant_o <= '0';

        spw_txwrite_o <= '0';
        spw_txflag_o  <= '0';
        spw_txdata_o  <= (others => '0');


        case owner is

            -------------------------------------------------------------------
            -- Image packet owns SpaceWire TX.
            -------------------------------------------------------------------
            when OWNER_IMAGE =>

                image_txrdy_o <= spw_txrdy_i;

                spw_txwrite_o <= image_txwrite_i;
                spw_txflag_o  <= image_txflag_i;
                spw_txdata_o  <= image_txdata_i;


            -------------------------------------------------------------------
            -- Housekeeping packet owns SpaceWire TX.
            -------------------------------------------------------------------
            when OWNER_HOUSEKEEPING =>

                hk_grant_o <= '1';
                hk_txrdy_o <= spw_txrdy_i;

                spw_txwrite_o <= hk_txwrite_i;
                spw_txflag_o  <= hk_txflag_i;
                spw_txdata_o  <= hk_txdata_i;


            -------------------------------------------------------------------
            -- Nobody currently owns the transmitter.
            -------------------------------------------------------------------
            when OWNER_NONE =>

                null;

        end case;

    end process;


    ---------------------------------------------------------------------------
    -- Ownership controller
    ---------------------------------------------------------------------------
    process (clk_i, reset_n_i)
    begin

        if reset_n_i = '0' then

            owner <= OWNER_NONE;


        elsif rising_edge(clk_i) then

            case owner is

                ---------------------------------------------------------------
                -- Select a new packet source.
                --
                -- An active image gets priority. This means housekeeping can
                -- never interrupt or delay an already active image packet.
                ---------------------------------------------------------------
                when OWNER_NONE =>

                    if image_busy_i = '1' then

                        owner <= OWNER_IMAGE;

                    elsif hk_pending_i = '1' then

                        owner <= OWNER_HOUSEKEEPING;

                    end if;


                ---------------------------------------------------------------
                -- Keep image ownership for the complete image packet.
                --
                -- camera_spw_tx keeps busy_o asserted while the image packet
                -- remains open, including between buffered image lines.
                ---------------------------------------------------------------
                when OWNER_IMAGE =>

                    if image_busy_i = '0' then

                        owner <= OWNER_NONE;

                    end if;


                ---------------------------------------------------------------
                -- Keep housekeeping ownership through its EOP.
                ---------------------------------------------------------------
                when OWNER_HOUSEKEEPING =>

                    if hk_done_i = '1' then

                        --------------------------------------------------------
                        -- If another housekeeping request became pending while
                        -- the previous packet was being transmitted, keep the
                        -- grant so the next response can start cleanly.
                        --------------------------------------------------------
                        if hk_pending_i = '1' then

                            owner <= OWNER_HOUSEKEEPING;

                        else

                            owner <= OWNER_NONE;

                        end if;

                    end if;


                ---------------------------------------------------------------
                -- Safety fallback
                ---------------------------------------------------------------
                when others =>

                    owner <= OWNER_NONE;

            end case;

        end if;

    end process;

end architecture rtl;
--------------------------------------------------------------------------------
-- spacewire_axis_rx_bridge.vhd
--
-- SpaceWire Light spwstream RX -> 32-bit AXI4-Stream bridge
--
-- SpaceWire Light application-side RX encoding used by this project:
--
--   rxflag = '0'                         -> normal data byte
--   rxflag = '1' and rxdata = x"00"     -> EOP
--   rxflag = '1' and rxdata = x"01"     -> EEP
--
-- Four SpaceWire data bytes are packed into one 32-bit AXI4-Stream beat:
--
--   first byte  -> TDATA(7 downto 0)
--   second byte -> TDATA(15 downto 8)
--   third byte  -> TDATA(23 downto 16)
--   fourth byte -> TDATA(31 downto 24)
--
-- TKEEP/TSTRB indicate which byte lanes are valid in the final partial word.
-- TLAST is asserted on the final data beat of a packet.
--
-- TID is fixed to 0 and TDEST is fixed to 0. CoreAXI4DMAController uses
-- TDEST[1:0] to choose one of four stream descriptor-address registers; this
-- project currently uses stream descriptor 0 only.
--
-- Important implementation detail:
-- A completely filled 32-bit word is held until the next SpaceWire N-Char is
-- known. This one-character look-ahead is required because an EOP/EEP arrives
-- *after* the final data byte. Without this, a packet whose length is exactly
-- a multiple of four bytes could be transmitted before the bridge knows that
-- the beat must have TLAST = '1'.
--
-- EEP handling:
-- The packet data is still forwarded with TLAST = '1'. packet_eep_o pulses for
-- one clock when the EEP is consumed so higher-level control/status logic can
-- mark the packet as erroneous.
--
-- Empty packets:
-- EOP/EEP with no data bytes is consumed, and the corresponding pulse output
-- is generated, but no zero-byte AXI4-Stream beat is emitted.
--
-- Backpressure:
-- AXI4-Stream output values remain stable while TVALID = '1' and TREADY = '0'.
-- When the internal buffers are full, spw_rx_read_o remains low so the
-- SpaceWire Light RX FIFO retains the next N-Char.
--------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;


entity spacewire_axis_rx_bridge is
  port (
    --------------------------------------------------------------------------
    -- Clock and reset
    --
    -- resetn_i is active low and synchronous to clk_i.
    --------------------------------------------------------------------------
    clk_i    : in  std_logic;
    resetn_i : in  std_logic;

    --------------------------------------------------------------------------
    -- SpaceWire Light spwstream receive interface
    --------------------------------------------------------------------------
    spw_rx_valid_i : in  std_logic;
    spw_rx_flag_i  : in  std_logic;
    spw_rx_data_i  : in  std_logic_vector(7 downto 0);
    spw_rx_read_o  : out std_logic;

    --------------------------------------------------------------------------
    -- AXI4-Stream master interface
    --------------------------------------------------------------------------
    m_axis_tdata_o  : out std_logic_vector(31 downto 0);
    m_axis_tkeep_o  : out std_logic_vector(3 downto 0);
    m_axis_tstrb_o  : out std_logic_vector(3 downto 0);
    m_axis_tvalid_o : out std_logic;
    m_axis_tready_i : in  std_logic;
    m_axis_tlast_o  : out std_logic;

    -- Required by CoreAXI4DMAController's AXI4-Stream target interface.
    -- This project uses a single stream, so TID and TDEST are fixed to zero.
    m_axis_tid_o    : out std_logic_vector(2 downto 0);
    m_axis_tdest_o  : out std_logic_vector(1 downto 0);

    --------------------------------------------------------------------------
    -- Packet-end status pulses
    --
    -- Each output is asserted for one clk_i cycle when the corresponding
    -- SpaceWire packet-ending N-Char is consumed.
    --------------------------------------------------------------------------
    packet_eop_o : out std_logic;
    packet_eep_o : out std_logic;

    --------------------------------------------------------------------------
    -- Invalid control indication
    --
    -- SpaceWire Light should only present x"00" (EOP) or x"01" (EEP) when
    -- rxflag = '1'. Any other flagged value is consumed and reported here.
    --------------------------------------------------------------------------
    invalid_control_o : out std_logic
  );
end entity spacewire_axis_rx_bridge;


architecture rtl of spacewire_axis_rx_bridge is

  --------------------------------------------------------------------------
  -- SpaceWire Light packet-ending values
  --------------------------------------------------------------------------
  constant C_SPW_EOP : std_logic_vector(7 downto 0) := x"00";
  constant C_SPW_EEP : std_logic_vector(7 downto 0) := x"01";

  --------------------------------------------------------------------------
  -- Packing buffer
  --
  -- pack_count = number of valid bytes currently stored.
  -- A count of 4 means a complete word is waiting for the next SpaceWire
  -- N-Char so the bridge can determine whether that word is the last beat.
  --------------------------------------------------------------------------
  subtype pack_count_t is natural range 0 to 4;

  signal pack_data  : std_logic_vector(31 downto 0) := (others => '0');
  signal pack_keep  : std_logic_vector(3 downto 0)  := (others => '0');
  signal pack_count : pack_count_t                  := 0;

  --------------------------------------------------------------------------
  -- Registered AXI4-Stream output beat
  --------------------------------------------------------------------------
  signal axis_data  : std_logic_vector(31 downto 0) := (others => '0');
  signal axis_keep  : std_logic_vector(3 downto 0)  := (others => '0');
  signal axis_valid : std_logic                     := '0';
  signal axis_last  : std_logic                     := '0';

  --------------------------------------------------------------------------
  -- A new output beat may be loaded when:
  --
  --   * no beat is currently valid, or
  --   * the current beat will be accepted on this clock edge.
  --
  -- This allows back-to-back AXI4-Stream beats without an unnecessary
  -- empty clock cycle between them.
  --------------------------------------------------------------------------
  signal axis_slot_available : std_logic;

  --------------------------------------------------------------------------
  -- Internal copy of the SpaceWire read/accept signal.
  --
  -- Using an internal signal instead of reading the OUT port keeps the
  -- component compatible with VHDL versions/tools that do not allow an
  -- output port to be read internally.
  --------------------------------------------------------------------------
  signal spw_rx_read_int : std_logic;

begin

  spw_rx_read_o <= spw_rx_read_int;

  --------------------------------------------------------------------------
  -- AXI4-Stream outputs
  --------------------------------------------------------------------------
  m_axis_tdata_o  <= axis_data;
  m_axis_tkeep_o  <= axis_keep;
  m_axis_tstrb_o  <= axis_keep;
  m_axis_tvalid_o <= axis_valid;
  m_axis_tlast_o  <= axis_last;

  -- CoreAXI4DMAController uses TDEST to select one of four stream descriptor
  -- address registers. This bridge uses stream/descriptor 0.
  m_axis_tid_o   <= "000";
  m_axis_tdest_o <= "00";

  axis_slot_available <=
    '1' when (axis_valid = '0') or (m_axis_tready_i = '1') else
    '0';


  --------------------------------------------------------------------------
  -- SpaceWire receive-side ready/read generation
  --
  -- spw_rx_read_o is only asserted when a valid N-Char is present and the
  -- bridge can safely consume it.
  --
  -- Normal data:
  --   pack_count < 4
  --       -> there is room in the packing buffer.
  --
  --   pack_count = 4
  --       -> the existing full word must first be transferred into the AXI
  --          output register, so an AXI output slot must be available.
  --
  -- EOP/EEP:
  --   pack_count = 0
  --       -> packet end can be consumed directly (empty packet).
  --
  --   pack_count > 0
  --       -> the buffered final word must be moved to the AXI output
  --          register with TLAST = '1'.
  --
  -- Invalid control characters are consumed to avoid deadlocking the RX FIFO.
  --------------------------------------------------------------------------
  SpwReadComb : process (
    resetn_i,
    spw_rx_valid_i,
    spw_rx_flag_i,
    spw_rx_data_i,
    pack_count,
    axis_slot_available
  )
  begin

    spw_rx_read_int <= '0';

    if resetn_i = '1' and spw_rx_valid_i = '1' then

      if spw_rx_flag_i = '0' then

        if pack_count < 4 then
          spw_rx_read_int <= '1';

        elsif axis_slot_available = '1' then
          spw_rx_read_int <= '1';

        end if;


      elsif spw_rx_data_i = C_SPW_EOP or
            spw_rx_data_i = C_SPW_EEP then

        if pack_count = 0 then
          spw_rx_read_int <= '1';

        elsif axis_slot_available = '1' then
          spw_rx_read_int <= '1';

        end if;


      else

        -- Unexpected flagged value. Consume it and raise invalid_control_o.
        spw_rx_read_int <= '1';

      end if;

    end if;

  end process SpwReadComb;


  --------------------------------------------------------------------------
  -- Main bridge process
  --------------------------------------------------------------------------
  BridgeProc : process (clk_i)
  begin

    if rising_edge(clk_i) then

      if resetn_i = '0' then

        pack_data  <= (others => '0');
        pack_keep  <= (others => '0');
        pack_count <= 0;

        axis_data  <= (others => '0');
        axis_keep  <= (others => '0');
        axis_valid <= '0';
        axis_last  <= '0';

        packet_eop_o      <= '0';
        packet_eep_o      <= '0';
        invalid_control_o <= '0';


      else

        --------------------------------------------------------------------
        -- Status outputs are one-clock pulses.
        --------------------------------------------------------------------
        packet_eop_o      <= '0';
        packet_eep_o      <= '0';
        invalid_control_o <= '0';


        --------------------------------------------------------------------
        -- Remove the current AXI beat when the receiver accepts it.
        --
        -- If a new beat is created later in this same clock cycle, the
        -- assignments in that branch override these defaults and TVALID
        -- remains asserted for a back-to-back transfer.
        --------------------------------------------------------------------
        if axis_valid = '1' and m_axis_tready_i = '1' then
          axis_valid <= '0';
          axis_last  <= '0';
        end if;


        --------------------------------------------------------------------
        -- Consume one SpaceWire N-Char when the spwstream handshake occurs.
        --------------------------------------------------------------------
        if spw_rx_valid_i = '1' and spw_rx_read_int = '1' then

          ------------------------------------------------------------------
          -- Normal SpaceWire data character
          ------------------------------------------------------------------
          if spw_rx_flag_i = '0' then

            case pack_count is

              when 0 =>
                pack_data(7 downto 0) <= spw_rx_data_i;
                pack_keep(0)          <= '1';
                pack_count            <= 1;

              when 1 =>
                pack_data(15 downto 8) <= spw_rx_data_i;
                pack_keep(1)           <= '1';
                pack_count             <= 2;

              when 2 =>
                pack_data(23 downto 16) <= spw_rx_data_i;
                pack_keep(2)            <= '1';
                pack_count              <= 3;

              when 3 =>
                pack_data(31 downto 24) <= spw_rx_data_i;
                pack_keep(3)            <= '1';
                pack_count              <= 4;

              when 4 =>
                ------------------------------------------------------------
                -- The previous four bytes form a complete word and the
                -- arrival of another DATA character proves that it was not
                -- the final word of the packet.
                --
                -- Send the previous word with TLAST = 0 and use the newly
                -- consumed byte as byte 0 of the next packed word.
                ------------------------------------------------------------
                axis_data  <= pack_data;
                axis_keep  <= "1111";
                axis_valid <= '1';
                axis_last  <= '0';

                pack_data  <= x"000000" & spw_rx_data_i;
                pack_keep  <= "0001";
                pack_count <= 1;

            end case;


          ------------------------------------------------------------------
          -- SpaceWire EOP
          ------------------------------------------------------------------
          elsif spw_rx_data_i = C_SPW_EOP then

            packet_eop_o <= '1';

            if pack_count > 0 then

              --------------------------------------------------------------
              -- The buffered bytes are the final data of the packet.
              --------------------------------------------------------------
              axis_data  <= pack_data;
              axis_keep  <= pack_keep;
              axis_valid <= '1';
              axis_last  <= '1';

              pack_data  <= (others => '0');
              pack_keep  <= (others => '0');
              pack_count <= 0;

            end if;


          ------------------------------------------------------------------
          -- SpaceWire EEP
          ------------------------------------------------------------------
          elsif spw_rx_data_i = C_SPW_EEP then

            packet_eep_o <= '1';

            if pack_count > 0 then

              --------------------------------------------------------------
              -- Preserve the bytes received before the EEP and terminate
              -- the AXI packet. packet_eep_o separately marks the SpaceWire
              -- packet as erroneous.
              --------------------------------------------------------------
              axis_data  <= pack_data;
              axis_keep  <= pack_keep;
              axis_valid <= '1';
              axis_last  <= '1';

              pack_data  <= (others => '0');
              pack_keep  <= (others => '0');
              pack_count <= 0;

            end if;


          ------------------------------------------------------------------
          -- Unexpected flagged SpaceWire value
          ------------------------------------------------------------------
          else

            invalid_control_o <= '1';

            -- Leave the currently packed packet bytes untouched.

          end if;

        end if;

      end if;

    end if;

  end process BridgeProc;

end architecture rtl;
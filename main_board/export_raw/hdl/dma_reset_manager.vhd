--------------------------------------------------------------------------------
-- dma_reset_manager.vhd
--
-- Local recovery reset manager for:
--   * CoreAXI4DMAController
--   * spacewire_axis_rx_bridge
--
-- Purpose:
--   The DMA controller can remain stuck after an interrupted/truncated
--   AXI4-Stream transfer.  This block allows the DMA and RX bridge to be
--   reset without resetting the SpaceWire core, AXI fabric, CPU or complete
--   FPGA design.
--
-- Behaviour:
--
--   1. fabric_reset_n_i = '0'
--        -> reset outputs assert immediately.
--
--   2. fabric_reset_n_i returns to '1'
--        -> reset release is synchronized to clk_i.
--
--   3. recovery_req_i = '1'
--        -> DMA and RX bridge are held in reset for RESET_CYCLES clocks.
--
--   recovery_req_i is expected to be synchronous to clk_i.
--
--------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;


entity dma_reset_manager is

  generic (
    -- Number of clk_i cycles for which the local recovery reset is asserted.
    RESET_CYCLES : positive := 16
  );

  port (
    --------------------------------------------------------------------------
    -- Clock
    --
    -- Connect this to the same clock used by CoreAXI4DMAController.
    --------------------------------------------------------------------------
    clk_i : in std_logic;

    --------------------------------------------------------------------------
    -- Existing system reset
    --
    -- Connect:
    --   FIC3_FABRIC_RESET_N -> fabric_reset_n_i
    --
    -- Active low.
    --------------------------------------------------------------------------
    fabric_reset_n_i : in std_logic;

    --------------------------------------------------------------------------
    -- Local DMA recovery request
    --
    -- Active high.
    --
    -- A one-clock pulse is sufficient.
    -- If kept high, reset remains asserted.
    --------------------------------------------------------------------------
    recovery_req_i : in std_logic;

    --------------------------------------------------------------------------
    -- Reset outputs
    --
    -- Active low.
    --------------------------------------------------------------------------
    dma_reset_n_o    : out std_logic;
    bridge_reset_n_o : out std_logic
  );

end entity dma_reset_manager;


architecture rtl of dma_reset_manager is

  --------------------------------------------------------------------------
  -- Synchronizer for release of the external active-low fabric reset.
  --
  -- Assertion is asynchronous.
  -- Deassertion propagates synchronously through two flip-flops.
  --------------------------------------------------------------------------
  signal fabric_reset_sync_ff1 : std_logic := '0';
  signal fabric_reset_sync_ff2 : std_logic := '0';

  --------------------------------------------------------------------------
  -- Local recovery reset
  --------------------------------------------------------------------------
  signal recovery_reset_active : std_logic := '1';

  signal reset_counter :
    integer range 0 to RESET_CYCLES := RESET_CYCLES;

begin

  --------------------------------------------------------------------------
  -- Fabric-reset synchronizer
  --
  -- Active-low reset asserts asynchronously.
  -- Release is synchronized to clk_i.
  --------------------------------------------------------------------------
  process(clk_i, fabric_reset_n_i)
  begin

    if fabric_reset_n_i = '0' then

      fabric_reset_sync_ff1 <= '0';
      fabric_reset_sync_ff2 <= '0';

    elsif rising_edge(clk_i) then

      fabric_reset_sync_ff1 <= '1';
      fabric_reset_sync_ff2 <= fabric_reset_sync_ff1;

    end if;

  end process;


  --------------------------------------------------------------------------
  -- Recovery reset generator
  --
  -- During system reset:
  --   hold the local reset active and preload the counter.
  --
  -- During normal operation:
  --   recovery_req_i reloads the counter and asserts reset.
  --
  -- The reset remains active for RESET_CYCLES complete clk_i cycles after
  -- the request disappears.
  --------------------------------------------------------------------------
  process(clk_i)
  begin

    if rising_edge(clk_i) then

      if fabric_reset_sync_ff2 = '0' then

        reset_counter         <= RESET_CYCLES;
        recovery_reset_active <= '1';

      elsif recovery_req_i = '1' then

        reset_counter         <= RESET_CYCLES;
        recovery_reset_active <= '1';

      elsif reset_counter > 0 then

        reset_counter         <= reset_counter - 1;
        recovery_reset_active <= '1';

      else

        recovery_reset_active <= '0';

      end if;

    end if;

  end process;


  --------------------------------------------------------------------------
  -- Reset outputs
  --
  -- fabric_reset_n_i is included directly so assertion remains immediate.
  --
  -- Deassertion cannot occur until:
  --   * fabric_reset_n_i is high,
  --   * its synchronized copy is high,
  --   * the recovery-reset counter has expired.
  --------------------------------------------------------------------------
  dma_reset_n_o <=
    fabric_reset_n_i and
    fabric_reset_sync_ff2 and
    not recovery_reset_active;

  bridge_reset_n_o <=
    fabric_reset_n_i and
    fabric_reset_sync_ff2 and
    not recovery_reset_active;


end architecture rtl;
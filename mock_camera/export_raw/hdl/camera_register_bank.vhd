library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.camera_vhd_pkg.all;


-------------------------------------------------------------------------------
-- Mock Camera Register Bank
--
-- Provides the housekeeping/configuration/status register space defined in
-- camera.xml.
--
-- The IP-XACT generated camera_vhd_pkg contains the register layout and
-- address decoder. This module provides the actual values.
-------------------------------------------------------------------------------

entity camera_register_bank is
    port (
        -----------------------------------------------------------------------
        -- Clock and reset
        -----------------------------------------------------------------------
        clk_i     : in  std_logic;
        reset_n_i : in  std_logic;

        -----------------------------------------------------------------------
        -- Current camera state
        -----------------------------------------------------------------------
        pattern_sel_i   : in  std_logic_vector(2 downto 0);
        bayer_pattern_i : in  std_logic_vector(1 downto 0);
        frame_active_i  : in  std_logic;

        -----------------------------------------------------------------------
        -- Command/event pulses
        -----------------------------------------------------------------------
        cmd_valid_i   : in  std_logic;
        cmd_error_i   : in  std_logic;
        start_frame_i : in  std_logic;
        abort_frame_i : in  std_logic;

        -----------------------------------------------------------------------
        -- Register read interface
        -----------------------------------------------------------------------
        read_address_i : in  std_logic_vector(7 downto 0);
        read_data_o    : out std_logic_vector(31 downto 0)
    );
end entity camera_register_bank;


architecture rtl of camera_register_bank is

    ---------------------------------------------------------------------------
    -- Identification / version constants
    ---------------------------------------------------------------------------

    -- ASCII "CAM1"
    constant DEVICE_ID_C :
        std_logic_vector(31 downto 0) := x"43414D31";

    -- Destination address is not finalized yet.
    -- It is currently only an identification field, not used for routing.
    constant DESTINATION_ADDRESS_C :
        std_logic_vector(7 downto 0) := x"00";

    -- Mock-camera command protocol ID.
    constant PROTOCOL_ID_C :
        std_logic_vector(7 downto 0) := x"01";

    -- Version 1.0.0
    constant PROTOCOL_VERSION_MAJOR_C :
        std_logic_vector(7 downto 0) := x"01";
    constant PROTOCOL_VERSION_MINOR_C :
        std_logic_vector(7 downto 0) := x"00";
    constant PROTOCOL_VERSION_PATCH_C :
        std_logic_vector(7 downto 0) := x"00";

    -- FPGA firmware version 1.0.0
    constant FW_VERSION_MAJOR_C :
        std_logic_vector(7 downto 0) := x"01";
    constant FW_VERSION_MINOR_C :
        std_logic_vector(7 downto 0) := x"00";
    constant FW_VERSION_PATCH_C :
        std_logic_vector(7 downto 0) := x"00";

    -- Register map version 1.0.0
    constant REGISTER_MAP_VERSION_MAJOR_C :
        std_logic_vector(7 downto 0) := x"01";
    constant REGISTER_MAP_VERSION_MINOR_C :
        std_logic_vector(7 downto 0) := x"00";
    constant REGISTER_MAP_VERSION_PATCH_C :
        std_logic_vector(7 downto 0) := x"00";


    ---------------------------------------------------------------------------
    -- Runtime counters
    ---------------------------------------------------------------------------

    signal tc_counter_reg :
        unsigned(31 downto 0) := (others => '0');

    signal frame_counter_reg :
        unsigned(31 downto 0) := (others => '0');

    signal abort_counter_reg :
        unsigned(31 downto 0) := (others => '0');

    signal command_error_counter_reg :
        unsigned(31 downto 0) := (others => '0');


    ---------------------------------------------------------------------------
    -- IP-XACT register record
    ---------------------------------------------------------------------------

    signal registers_s : camera_in_record_type;

    -- Explicitly constrain the return value of read_camera().
    -- This avoids an ambiguous unconstrained std_ulogic_vector conversion
    -- in Libero/Synplify.
    signal read_data_s : std_ulogic_vector(31 downto 0);

begin


    ---------------------------------------------------------------------------
    -- Runtime counters
    ---------------------------------------------------------------------------

    process (clk_i, reset_n_i)
    begin

        if reset_n_i = '0' then

            tc_counter_reg            <= (others => '0');
            frame_counter_reg         <= (others => '0');
            abort_counter_reg         <= (others => '0');
            command_error_counter_reg <= (others => '0');

        elsif rising_edge(clk_i) then

            -- Count valid commands accepted by the command parser.
            if cmd_valid_i = '1' then
                tc_counter_reg <= tc_counter_reg + 1;
            end if;

            -- Count accepted frame-start requests.
            if start_frame_i = '1' then
                frame_counter_reg <= frame_counter_reg + 1;
            end if;

            -- Count accepted abort requests.
            if abort_frame_i = '1' then
                abort_counter_reg <= abort_counter_reg + 1;
            end if;

            -- Count command parser errors.
            if cmd_error_i = '1' then
                command_error_counter_reg <=
                    command_error_counter_reg + 1;
            end if;

        end if;

    end process;


    ---------------------------------------------------------------------------
    -- Identification
    ---------------------------------------------------------------------------

    registers_s.device_id <= (
        id => DEVICE_ID_C
    );

    registers_s.destination_address <= (
        unused0 => (others => '0'),
        address => DESTINATION_ADDRESS_C
    );

    registers_s.protocol_id <= (
        unused0 => (others => '0'),
        id      => PROTOCOL_ID_C
    );

    registers_s.protocol_version <= (
        unused0 => (others => '0'),
        major   => PROTOCOL_VERSION_MAJOR_C,
        minor   => PROTOCOL_VERSION_MINOR_C,
        patch   => PROTOCOL_VERSION_PATCH_C
    );

    registers_s.fw_version <= (
        unused0 => (others => '0'),
        major   => FW_VERSION_MAJOR_C,
        minor   => FW_VERSION_MINOR_C,
        patch   => FW_VERSION_PATCH_C
    );

    registers_s.register_map_version <= (
        unused0 => (others => '0'),
        major   => REGISTER_MAP_VERSION_MAJOR_C,
        minor   => REGISTER_MAP_VERSION_MINOR_C,
        patch   => REGISTER_MAP_VERSION_PATCH_C
    );


    ---------------------------------------------------------------------------
    -- Capabilities
    --
    -- Only advertise features that actually exist.
    ---------------------------------------------------------------------------

    registers_s.capabilities <= (
        unused0            => (others => '0'),
        bayer              => '1',
        logical_address    => '0',
        stored_patterns    => '0',
        image_corrections  => '0',
        integration_time   => '0',
        monitor_values     => '0',
        bist               => '0',
        generated_patterns => '1'
    );


    ---------------------------------------------------------------------------
    -- Camera state
    ---------------------------------------------------------------------------

    -- No real BIST has been implemented yet.
    registers_s.bist_status <= (
        unused0    => (others => '0'),
        error_code => (others => '0'),
        failed     => '0',
        test_id    => (others => '0')
    );


    ---------------------------------------------------------------------------
    -- Operating mode
    --
    -- 1 = standby
    -- 4 = single imaging
    ---------------------------------------------------------------------------

    registers_s.operating_mode.unused0 <= (others => '0');

    registers_s.operating_mode.camera_mode <=
        "0100" when frame_active_i = '1'
        else
        "0001";


    ---------------------------------------------------------------------------
    -- Current image source
    --
    -- 3 = generated patterns
    ---------------------------------------------------------------------------

    registers_s.image_source <= (
        unused0 => (others => '0'),
        source  => "0011"
    );


    ---------------------------------------------------------------------------
    -- Current pattern / Bayer configuration
    ---------------------------------------------------------------------------

    registers_s.pattern <= (
        unused0    => (others => '0'),
        pattern_id => pattern_sel_i
    );

    registers_s.bayer <= (
        unused0 => (others => '0'),
        pattern => bayer_pattern_i
    );


    ---------------------------------------------------------------------------
    -- Camera status
    ---------------------------------------------------------------------------

    registers_s.camera_status <= (
        unused0       => (others => '0'),
        error_present => '0',
        bist_running  => '0',
        frame_active  => frame_active_i
    );

    registers_s.last_error <= (
        unused0 => (others => '0'),
        code    => (others => '0')
    );


    ---------------------------------------------------------------------------
    -- Future image configuration
    --
    -- Registers already exist in the map but the corresponding functionality
    -- is not implemented yet.
    ---------------------------------------------------------------------------

    registers_s.integration_time <= (
        microseconds => (others => '0')
    );

    registers_s.lup_config <= (
        unused0   => (others => '0'),
        enable    => '0',
        threshold => (others => '0')
    );

    registers_s.image_corrections <= (
        unused0   => (others => '0'),
        plr       => (others => '0'),
        corner    => (others => '0'),
        binning   => '0',
        gain      => '0',
        offset    => '0',
        bad_pixel => '0'
    );

    registers_s.nuc_lut_version <= (
        unused0 => (others => '0'),
        version => (others => '0')
    );

    registers_s.bp_lut_version <= (
        unused0 => (others => '0'),
        version => (others => '0')
    );

    registers_s.test_pattern_a_version <= (
        unused0 => (others => '0'),
        version => (others => '0')
    );

    registers_s.test_pattern_b_version <= (
        unused0 => (others => '0'),
        version => (others => '0')
    );


    ---------------------------------------------------------------------------
    -- Image dimensions
    --
    -- Mock camera currently generates 64 x 64 RGB images.
    ---------------------------------------------------------------------------

    registers_s.image_size <= (
        height => x"0040",
        width  => x"0040"
    );


    ---------------------------------------------------------------------------
    -- Telecommand / event counters
    ---------------------------------------------------------------------------

    registers_s.tc_counter.count <=
        std_logic_vector(tc_counter_reg);

    -- Not implemented yet: command handler does not currently expose opcode.
    registers_s.last_tc_id <= (
        unused0 => (others => '0'),
        id      => (others => '0')
    );

    registers_s.last_tc_status <= (
        unused0      => (others => '0'),
        crc_error    => '0',
        length_error => '0',
        id_error     => '0',
        data_error   => '0',
        ack          => '0'
    );

    registers_s.frame_counter.count <=
        std_logic_vector(frame_counter_reg);

    registers_s.abort_counter.count <=
        std_logic_vector(abort_counter_reg);

    registers_s.command_error_counter.count <=
        std_logic_vector(command_error_counter_reg);

    -- Uptime will be implemented once we deliberately define its clock basis.
    registers_s.uptime_seconds.seconds <= (others => '0');


    ---------------------------------------------------------------------------
    -- Monitor values
    --
    -- No hardware monitor interface has been connected yet, therefore
    -- MONITOR_VALID is zero and all values return zero.
    ---------------------------------------------------------------------------

    registers_s.monitor_valid <= (
        unused0              => (others => '0'),
        power_temperature    => '0',
        fpga_temperature     => '0',
        input_5v_current     => '0',
        io_3v3_voltage       => '0',
        io_3v3_current       => '0',
        core_1v2_voltage     => '0',
        core_1v2_current     => '0',
        vdd20_voltage        => '0',
        detector_temperature => '0'
    );

    registers_s.temp_detector.temp_detector <= (others => '0');
    registers_s.vdd20_voltage.vdd20_voltage <= (others => '0');
    registers_s.core_1v2_current.core_1v2_current <= (others => '0');
    registers_s.core_1v2_voltage.core_1v2_voltage <= (others => '0');
    registers_s.io_3v3_current.io_3v3_current <= (others => '0');
    registers_s.io_3v3_voltage.io_3v3_voltage <= (others => '0');
    registers_s.input_5v_current.input_5v_current <= (others => '0');
    registers_s.temp_fpga.temp_fpga <= (others => '0');
    registers_s.temp_power.temp_power <= (others => '0');


    ---------------------------------------------------------------------------
    -- Future SpaceWire statistics
    ---------------------------------------------------------------------------

    registers_s.spw_rx_packet_counter.spw_rx_packet_counter <=
        (others => '0');

    registers_s.spw_tx_packet_counter.spw_tx_packet_counter <=
        (others => '0');

    registers_s.spw_error_counter.spw_error_counter <=
        (others => '0');

    registers_s.last_spw_error.last_spw_error <=
        (others => '0');


    ---------------------------------------------------------------------------
    -- Register read
    --
    -- Address decoding is generated directly from camera.xml.
    ---------------------------------------------------------------------------

    read_data_s <= read_camera(
        registers_s,
        std_ulogic_vector(read_address_i)
    );

    read_data_o <= std_logic_vector(read_data_s);

end architecture rtl;
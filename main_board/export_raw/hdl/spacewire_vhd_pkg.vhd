--
-- Automatically generated
-- with the command 'ipxact2vhdl -s /home/arthur-22/spacewire/gateware/sources/FPGA-design/script_support/components/SYZYGY/SPACEWIRE/ipxact/spacewire.xml -d /home/arthur-22/spacewire/gateware/sources/FPGA-design/script_support/components/SYZYGY/SPACEWIRE/ipxact/generated -c /home/arthur-22/tools/ipxact2systemverilog/example/input/default.ini'
--
-- Do not manually edit!
--
-- VHDL 93
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package spacewire_vhd_pkg is

  constant addr_width : natural := 5;
  constant data_width : natural := 32;



  constant control_addr : natural := 0;  -- 0x00
  constant status_addr : natural := 4;  -- 0x04
  constant tx_data_addr : natural := 8;  -- 0x08
  constant rx_data_addr : natural := 12;  -- 0x0c
  constant tx_divider_addr : natural := 16;  -- 0x10
  constant errors_addr : natural := 20;  -- 0x14
  constant id_addr : natural := 24;  -- 0x18
  constant led_addr : natural := 28;  -- 0x1c

  constant control_reset_value : std_ulogic_vector(data_width-1 downto 0) := std_ulogic_vector(to_unsigned(0, data_width));  -- 0x00000000
    -- unused0 = 0x00000000
    -- link_disable = 0x0
    -- autostart = 0x0
    -- link_start = 0x0
  constant tx_data_reset_value : std_ulogic_vector(data_width-1 downto 0) := std_ulogic_vector(to_unsigned(0, data_width));  -- 0x00000000
    -- unused0 = 0x000000
    -- flag = 0x0
    -- data = 0x00
  constant tx_divider_reset_value : std_ulogic_vector(data_width-1 downto 0) := std_ulogic_vector(to_unsigned(4, data_width));  -- 0x00000004
    -- unused0 = 0x000000
    -- divider = 0x04
  constant led_reset_value : std_ulogic_vector(data_width-1 downto 0) := std_ulogic_vector(to_unsigned(0, data_width));  -- 0x00000000
    -- unused0 = 0x00000000
    -- enable = 0x0


  type control_record_type is record
    unused0 : std_ulogic_vector(28 downto 0); -- [31:3]
    link_disable : std_ulogic; -- [2]
    autostart : std_ulogic; -- [1]
    link_start : std_ulogic; -- [0]
  end record;

  type status_record_type is record
    unused0 : std_ulogic_vector(24 downto 0); -- [31:7]
    rx_half_full : std_ulogic; -- [6]
    rx_valid : std_ulogic; -- [5]
    tx_half_full : std_ulogic; -- [4]
    tx_ready : std_ulogic; -- [3]
    running : std_ulogic; -- [2]
    connecting : std_ulogic; -- [1]
    started : std_ulogic; -- [0]
  end record;

  type tx_data_record_type is record
    unused0 : std_ulogic_vector(22 downto 0); -- [31:9]
    flag : std_ulogic; -- [8]
    data : std_ulogic_vector(7 downto 0); -- [7:0]
  end record;

  type rx_data_record_type is record
    unused0 : std_ulogic_vector(21 downto 0); -- [31:10]
    valid : std_ulogic; -- [9]
    flag : std_ulogic; -- [8]
    data : std_ulogic_vector(7 downto 0); -- [7:0]
  end record;

  type tx_divider_record_type is record
    unused0 : std_ulogic_vector(23 downto 0); -- [31:8]
    divider : std_ulogic_vector(7 downto 0); -- [7:0]
  end record;

  type errors_record_type is record
    unused0 : std_ulogic_vector(27 downto 0); -- [31:4]
    credit : std_ulogic; -- [3]
    escape : std_ulogic; -- [2]
    parity : std_ulogic; -- [1]
    disconnect_error : std_ulogic; -- [0]
  end record;

  type id_record_type is record
    id : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type led_record_type is record
    unused0 : std_ulogic_vector(30 downto 0); -- [31:1]
    enable : std_ulogic; -- [0]
  end record;

  type spacewire_in_record_type is record
    status : status_record_type; -- addr 0x04
    rx_data : rx_data_record_type; -- addr 0x0c
    errors : errors_record_type; -- addr 0x14
    id : id_record_type; -- addr 0x18
  end record;

  type spacewire_out_record_type is record
    control : control_record_type; -- addr 0x00
    tx_data : tx_data_record_type; -- addr 0x08
    tx_divider : tx_divider_record_type; -- addr 0x10
    led : led_record_type; -- addr 0x1c
  end record;

  function read_spacewire(registers_i : spacewire_in_record_type;
                          registers_o : spacewire_out_record_type;
                          address : std_ulogic_vector(addr_width-1 downto 0)
                          ) return std_ulogic_vector;

  function write_spacewire(value : std_ulogic_vector(data_width-1 downto 0);
                           address : std_ulogic_vector(addr_width-1 downto 0);
                           registers_o : spacewire_out_record_type
                           ) return spacewire_out_record_type;

  function reset_spacewire return spacewire_out_record_type;
  function reset_spacewire(address: std_ulogic_vector(addr_width-1 downto 0);
                           registers_o : spacewire_out_record_type
                           ) return spacewire_out_record_type;

end;


package body spacewire_vhd_pkg is

  function control_record_type_to_sulv(v : control_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 3) := v.unused0;
    r(2) := v.link_disable;
    r(1) := v.autostart;
    r(0) := v.link_start;
    return r;
  end function;

  function sulv_to_control_record_type(v : std_ulogic_vector) return control_record_type is
    variable r : control_record_type;
  begin
    r.unused0 := v(31 downto 3);
    r.link_disable := v(2);
    r.autostart := v(1);
    r.link_start := v(0);
    return r;
  end function;

  function status_record_type_to_sulv(v : status_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 7) := v.unused0;
    r(6) := v.rx_half_full;
    r(5) := v.rx_valid;
    r(4) := v.tx_half_full;
    r(3) := v.tx_ready;
    r(2) := v.running;
    r(1) := v.connecting;
    r(0) := v.started;
    return r;
  end function;

  function sulv_to_status_record_type(v : std_ulogic_vector) return status_record_type is
    variable r : status_record_type;
  begin
    r.unused0 := v(31 downto 7);
    r.rx_half_full := v(6);
    r.rx_valid := v(5);
    r.tx_half_full := v(4);
    r.tx_ready := v(3);
    r.running := v(2);
    r.connecting := v(1);
    r.started := v(0);
    return r;
  end function;

  function tx_data_record_type_to_sulv(v : tx_data_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 9) := v.unused0;
    r(8) := v.flag;
    r(7 downto 0) := v.data;
    return r;
  end function;

  function sulv_to_tx_data_record_type(v : std_ulogic_vector) return tx_data_record_type is
    variable r : tx_data_record_type;
  begin
    r.unused0 := v(31 downto 9);
    r.flag := v(8);
    r.data := v(7 downto 0);
    return r;
  end function;

  function rx_data_record_type_to_sulv(v : rx_data_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 10) := v.unused0;
    r(9) := v.valid;
    r(8) := v.flag;
    r(7 downto 0) := v.data;
    return r;
  end function;

  function sulv_to_rx_data_record_type(v : std_ulogic_vector) return rx_data_record_type is
    variable r : rx_data_record_type;
  begin
    r.unused0 := v(31 downto 10);
    r.valid := v(9);
    r.flag := v(8);
    r.data := v(7 downto 0);
    return r;
  end function;

  function tx_divider_record_type_to_sulv(v : tx_divider_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 8) := v.unused0;
    r(7 downto 0) := v.divider;
    return r;
  end function;

  function sulv_to_tx_divider_record_type(v : std_ulogic_vector) return tx_divider_record_type is
    variable r : tx_divider_record_type;
  begin
    r.unused0 := v(31 downto 8);
    r.divider := v(7 downto 0);
    return r;
  end function;

  function errors_record_type_to_sulv(v : errors_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 4) := v.unused0;
    r(3) := v.credit;
    r(2) := v.escape;
    r(1) := v.parity;
    r(0) := v.disconnect_error;
    return r;
  end function;

  function sulv_to_errors_record_type(v : std_ulogic_vector) return errors_record_type is
    variable r : errors_record_type;
  begin
    r.unused0 := v(31 downto 4);
    r.credit := v(3);
    r.escape := v(2);
    r.parity := v(1);
    r.disconnect_error := v(0);
    return r;
  end function;

  function id_record_type_to_sulv(v : id_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.id;
    return r;
  end function;

  function sulv_to_id_record_type(v : std_ulogic_vector) return id_record_type is
    variable r : id_record_type;
  begin
    r.id := v(31 downto 0);
    return r;
  end function;

  function led_record_type_to_sulv(v : led_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 1) := v.unused0;
    r(0) := v.enable;
    return r;
  end function;

  function sulv_to_led_record_type(v : std_ulogic_vector) return led_record_type is
    variable r : led_record_type;
  begin
    r.unused0 := v(31 downto 1);
    r.enable := v(0);
    return r;
  end function;

  function read_spacewire(registers_i : spacewire_in_record_type;
                          registers_o : spacewire_out_record_type;
                          address : std_ulogic_vector(addr_width-1 downto 0)
                          ) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    case to_integer(unsigned(address)) is
      when control_addr => r:= control_record_type_to_sulv(registers_o.control);
      when status_addr => r:= status_record_type_to_sulv(registers_i.status);
      when tx_data_addr => r:= tx_data_record_type_to_sulv(registers_o.tx_data);
      when rx_data_addr => r:= rx_data_record_type_to_sulv(registers_i.rx_data);
      when tx_divider_addr => r:= tx_divider_record_type_to_sulv(registers_o.tx_divider);
      when errors_addr => r:= errors_record_type_to_sulv(registers_i.errors);
      when id_addr => r:= id_record_type_to_sulv(registers_i.id);
      when led_addr => r:= led_record_type_to_sulv(registers_o.led);
      when others => r := (others => '0');
    end case;
    return r;
  end function;

  function write_spacewire(value : std_ulogic_vector(data_width-1 downto 0);
                           address : std_ulogic_vector(addr_width-1 downto 0);
                           registers_o : spacewire_out_record_type
                           ) return spacewire_out_record_type is
    variable r : spacewire_out_record_type;
  begin
    r := registers_o;
    case to_integer(unsigned(address)) is
         when control_addr => r.control := sulv_to_control_record_type(value);
         when tx_data_addr => r.tx_data := sulv_to_tx_data_record_type(value);
         when tx_divider_addr => r.tx_divider := sulv_to_tx_divider_record_type(value);
         when led_addr => r.led := sulv_to_led_record_type(value);
      when others => null;
    end case;
    return r;
  end function;

  function reset_spacewire return spacewire_out_record_type is
    variable r : spacewire_out_record_type;
  begin
         r.control := sulv_to_control_record_type(control_reset_value);
         r.tx_data := sulv_to_tx_data_record_type(tx_data_reset_value);
         r.tx_divider := sulv_to_tx_divider_record_type(tx_divider_reset_value);
         r.led := sulv_to_led_record_type(led_reset_value);
    return r;
  end function;

  function reset_spacewire(address: std_ulogic_vector(addr_width-1 downto 0);
                           registers_o : spacewire_out_record_type
                           ) return spacewire_out_record_type is
    variable r : spacewire_out_record_type;
  begin
    r := registers_o;
    case to_integer(unsigned(address)) is
         when control_addr => r.control := sulv_to_control_record_type(control_reset_value);
         when tx_data_addr => r.tx_data := sulv_to_tx_data_record_type(tx_data_reset_value);
         when tx_divider_addr => r.tx_divider := sulv_to_tx_divider_record_type(tx_divider_reset_value);
         when led_addr => r.led := sulv_to_led_record_type(led_reset_value);
      when others => null;
    end case;
    return r;
  end function;

end package body;

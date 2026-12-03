library ieee;
use ieee.std_logic_1164.all;

entity microcontrolador_principal is
    generic (
        -- 250000000 ciclos equivalen a 5 segundos con reloj de 50 MHz
        ciclos_cinco_segundos : integer := 250000000
    );
    port (
        reloj              : in  std_logic;
        reinicio_n         : in  std_logic;
        interruptor_modo   : in  std_logic; -- '0' modo manual, '1' modo automatico
        interruptor_luz    : in  std_logic; -- control manual de iluminacion
        interruptor_vent   : in  std_logic; -- control manual de ventilacion
        salida_luz         : out std_logic; -- senal hacia actuador de iluminacion
        salida_vent        : out std_logic; -- senal hacia actuador de ventilacion
        depuracion_pc      : out std_logic_vector(7 downto 0);
        depuracion_ir      : out std_logic_vector(7 downto 0);
        depuracion_cero    : out std_logic
    );
end microcontrolador_principal;

architecture estructural of microcontrolador_principal is

    -- Senales del camino de control
    signal incrementar_dir      : std_logic;
    signal cargar_salto         : std_logic;
    signal cargar_instruccion   : std_logic;
    signal escribir_registro    : std_logic;
    signal escribir_memoria     : std_logic;
    signal origen_dato_registro : std_logic;
    signal operacion_alu        : std_logic_vector(2 downto 0);
    signal codigo_operacion     : std_logic_vector(3 downto 0);

    -- Senales del camino de direcciones
    signal dir_programa         : std_logic_vector(7 downto 0);
    signal dir_datos            : std_logic_vector(7 downto 0);
    signal hab_escritura_ram    : std_logic;
    signal hab_salida_io        : std_logic;

    -- Senales del camino de datos
    signal instruccion_rom      : std_logic_vector(7 downto 0);
    signal instruccion_actual   : std_logic_vector(7 downto 0);
    signal selector_reg_a       : std_logic_vector(1 downto 0);
    signal selector_reg_b       : std_logic_vector(1 downto 0);
    signal dato_reg_a           : std_logic_vector(7 downto 0);
    signal dato_reg_b           : std_logic_vector(7 downto 0);
    signal resultado_alu        : std_logic_vector(7 downto 0);
    signal bandera_cero         : std_logic;
    signal dato_ram             : std_logic_vector(7 downto 0);
    signal dato_entrada_control : std_logic_vector(7 downto 0);
    signal dato_para_registro   : std_logic_vector(7 downto 0);

begin

    -- Campos decodificados de la instruccion actual de 8 bits
    codigo_operacion <= instruccion_actual(7 downto 4);
    selector_reg_a   <= instruccion_actual(3 downto 2);
    selector_reg_b   <= instruccion_actual(1 downto 0);

    -- Direccion de datos apuntada por el segundo registro seleccionado
    dir_datos <= dato_reg_b;

    -- Camino de control: maquina de estados buscar, decodificar y ejecutar
    instancia_unidad_control : entity work.unidad_control
        port map (
            reloj                => reloj,
            reinicio_n           => reinicio_n,
            codigo_operacion     => codigo_operacion,
            incrementar_dir      => incrementar_dir,
            cargar_salto         => cargar_salto,
            cargar_instruccion   => cargar_instruccion,
            escribir_registro    => escribir_registro,
            escribir_memoria     => escribir_memoria,
            origen_dato_registro => origen_dato_registro,
            operacion_alu        => operacion_alu
        );

    -- Camino de direcciones: contador de programa y decodificacion de memoria/perifericos
    instancia_contador_programa : entity work.contador_programa
        port map (
            reloj              => reloj,
            reinicio_n         => reinicio_n,
            incrementar_dir    => incrementar_dir,
            cargar_salto       => cargar_salto,
            direccion_salto    => dato_reg_b,
            direccion_programa => dir_programa
        );

    instancia_decodificador_direcciones : entity work.decodificador_direcciones
        port map (
            direccion_datos         => dir_datos,
            escribir_memoria        => escribir_memoria,
            origen_dato_registro    => origen_dato_registro,
            dato_alu                => resultado_alu,
            dato_ram                => dato_ram,
            dato_entrada_control    => dato_entrada_control,
            habilitar_escritura_ram => hab_escritura_ram,
            habilitar_salida_io     => hab_salida_io,
            dato_para_registro      => dato_para_registro
        );

    -- Camino de datos: rom, registro de instruccion, registros, alu, ram y control de tiempo/salidas
    instancia_memoria_programa : entity work.memoria_programa
        port map (
            direccion => dir_programa,
            dato_out  => instruccion_rom
        );

    instancia_registro_instruccion : entity work.registro_instruccion
        port map (
            reloj               => reloj,
            reinicio_n          => reinicio_n,
            habilitar_carga     => cargar_instruccion,
            instruccion_entrada => instruccion_rom,
            instruccion_actual  => instruccion_actual
        );

    instancia_banco_registros : entity work.banco_registros
        port map (
            reloj               => reloj,
            reinicio_n          => reinicio_n,
            habilitar_escritura => escribir_registro,
            selector_reg_a      => selector_reg_a,
            selector_reg_b      => selector_reg_b,
            dato_escritura      => dato_para_registro,
            salida_reg_a        => dato_reg_a,
            salida_reg_b        => dato_reg_b
        );

    instancia_alu : entity work.unidad_aritmetica_logica
        port map (
            operando_a         => dato_reg_a,
            operando_b         => dato_reg_b,
            selector_operacion => operacion_alu,
            resultado          => resultado_alu,
            bandera_cero       => bandera_cero
        );

    instancia_memoria_datos : entity work.memoria_datos
        port map (
            reloj               => reloj,
            habilitar_escritura => hab_escritura_ram,
            direccion           => dir_datos,
            dato_entrada        => dato_reg_a,
            dato_salida         => dato_ram
        );

    instancia_control_tiempo_salidas : entity work.control_tiempo_salidas
        generic map (
            ciclos_cinco_segundos => ciclos_cinco_segundos
        )
        port map (
            reloj              => reloj,
            reinicio_n         => reinicio_n,
            interruptor_modo   => interruptor_modo,
            interruptor_luz    => interruptor_luz,
            interruptor_vent   => interruptor_vent,
            escribir_salida    => hab_salida_io,
            dato_desde_cpu     => dato_reg_a,
            estado_entrada_out => dato_entrada_control,
            salida_luz         => salida_luz,
            salida_vent        => salida_vent
        );

    -- Senales de apoyo para observacion y pruebas
    depuracion_pc   <= dir_programa;
    depuracion_ir   <= instruccion_actual;
    depuracion_cero <= bandera_cero;

end estructural;
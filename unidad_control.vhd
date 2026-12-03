library ieee;
use ieee.std_logic_1164.all;

entity unidad_control is
    port (
        reloj                   : in  std_logic;
        reinicio_n              : in  std_logic;
        codigo_operacion        : in  std_logic_vector(3 downto 0);
        incrementar_dir         : out std_logic;
        cargar_salto            : out std_logic;
        cargar_instruccion      : out std_logic;
        escribir_registro       : out std_logic;
        escribir_memoria        : out std_logic;
        origen_dato_registro    : out std_logic; -- '0' resultado alu, '1' lectura memoria o entrada
        operacion_alu           : out std_logic_vector(2 downto 0)
    );
end unidad_control;

architecture comportamiento of unidad_control is
    type tipo_estado is (
        estado_buscar,
        estado_decodificar,
        estado_ejecutar_alu,
        estado_ejecutar_cargar,
        estado_ejecutar_guardar,
        estado_ejecutar_salto,
        estado_ejecutar_espera
    );
    signal estado_actual, estado_siguiente : tipo_estado;
begin

    -- Registro de estado de la maquina de control
    process (reloj, reinicio_n)
    begin
        if reinicio_n = '0' then
            estado_actual <= estado_buscar;
        elsif rising_edge(reloj) then
            estado_actual <= estado_siguiente;
        end if;
    end process;

    -- Logica de transicion y activacion de senales de control
    process (estado_actual, codigo_operacion)
    begin
        incrementar_dir      <= '0';
        cargar_salto         <= '0';
        cargar_instruccion   <= '0';
        escribir_registro    <= '0';
        escribir_memoria     <= '0';
        origen_dato_registro <= '0';
        operacion_alu        <= "000";
        estado_siguiente     <= estado_buscar;

        case estado_actual is
            -- Lee la instruccion de la rom y avanza el contador
            when estado_buscar =>
                cargar_instruccion <= '1';
                incrementar_dir    <= '1';
                estado_siguiente   <= estado_decodificar;

            -- Clasifica el codigo de operacion recibido
            when estado_decodificar =>
                case codigo_operacion is
                    when "0001" | "0010" | "0011" | "0100" | "0101" =>
                        estado_siguiente <= estado_ejecutar_alu;
                    when "0110" =>
                        estado_siguiente <= estado_ejecutar_cargar;
                    when "0111" =>
                        estado_siguiente <= estado_ejecutar_guardar;
                    when "1000" =>
                        estado_siguiente <= estado_ejecutar_salto;
                    when others =>
                        estado_siguiente <= estado_ejecutar_espera;
                end case;

            -- Ejecuta operaciones aritmeticas o logicas y guarda en registro destino
            when estado_ejecutar_alu =>
                escribir_registro    <= '1';
                origen_dato_registro <= '0';
                case codigo_operacion is
                    when "0001" => operacion_alu <= "000"; -- suma
                    when "0010" => operacion_alu <= "001"; -- resta
                    when "0011" => operacion_alu <= "010"; -- y logica
                    when "0100" => operacion_alu <= "011"; -- o logica
                    when "0101" => operacion_alu <= "110"; -- incremento
                    when others => operacion_alu <= "000";
                end case;
                estado_siguiente <= estado_buscar;

            -- Lee dato desde memoria o puerto mapeado hacia un registro
            when estado_ejecutar_cargar =>
                origen_dato_registro <= '1';
                escribir_registro    <= '1';
                estado_siguiente     <= estado_buscar;

            -- Guarda el valor de un registro en memoria o puerto de salida
            when estado_ejecutar_guardar =>
                escribir_memoria <= '1';
                estado_siguiente <= estado_buscar;

            -- Salta a la direccion contenida en el segundo registro
            when estado_ejecutar_salto =>
                cargar_salto     <= '1';
                estado_siguiente <= estado_buscar;

            -- Ciclo sin operacion
            when estado_ejecutar_espera =>
                estado_siguiente <= estado_buscar;
        end case;
    end process;

end comportamiento;
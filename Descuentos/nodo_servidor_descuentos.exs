# Carga de módulos locales
Code.require_file("item.ex", __DIR__)
Code.require_file("carrito.ex", __DIR__)
Code.require_file("benchmark.ex", __DIR__)
Code.require_file("descuentos.exs", __DIR__)   # <- tu módulo pegado en el mensaje

defmodule NodoServidorDescuentos do
  @nombre_proceso :servicio_descuentos

  def main do
    IO.puts("SERVIDOR node() = #{inspect(node())}")
    Process.register(self(), @nombre_proceso)
    IO.puts("SERVIDOR: proceso registrado como #{@nombre_proceso}")
    loop()
  end

  defp loop do
    receive do
      {from, :run} ->
        carritos = Descuentos.lista_carritos()

        t_sec =
          Benchmark.determinar_tiempo_ejecucion({Descuentos, :totales_secuencial, [carritos]})

        t_conc =
          Benchmark.determinar_tiempo_ejecucion({Descuentos, :totales_concurrente, [carritos]})

        speedup =
          Benchmark.calcular_speedup(t_conc, t_sec)
          |> Float.round(2)

        # Resultados detallados (secuencial y concurrente)
        seq  = Descuentos.totales_secuencial(carritos)   # [{id, total, regla}, ...]
        conc = Descuentos.totales_concurrente(carritos)

        payload = %{
          t_sec: t_sec,
          t_conc: t_conc,
          speedup: speedup,
          msg: Benchmark.generar_mensaje(t_conc, t_sec),
          seq: seq,
          conc: conc
        }

        send(from, {:ok, payload})
        loop()

      {from, :fin} ->
        IO.puts("SERVIDOR: fin solicitado por #{inspect(from)}")
        send(from, :fin)
        loop()

      other ->
        IO.puts("SERVIDOR: mensaje desconocido #{inspect(other)}")
        loop()
    end
  end
end

NodoServidorDescuentos.main()

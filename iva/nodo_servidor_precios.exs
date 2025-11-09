# Carga de módulos (usa __DIR__, no _DIR_)
Code.require_file("producto.ex", __DIR__)
Code.require_file("benchmark.ex", __DIR__)
Code.require_file("precios.exs", __DIR__)

defmodule NodoServidorPrecios do
  @nombre_proceso :servicio_precios

  def main do
    IO.puts("SERVIDOR node() = #{inspect(node())}")
    Process.register(self(), @nombre_proceso)
    IO.puts("SERVIDOR: proceso registrado como #{@nombre_proceso}")
    loop()
  end

  defp loop do
    receive do
      {from, :run} ->
        productos = Precios.lista_productos()

        t_seq =
          Benchmark.determinar_tiempo_ejecucion({Precios, :precios_secuencial, [productos]})

        t_conc =
          Benchmark.determinar_tiempo_ejecucion({Precios, :precios_concurrente, [productos]})

        speedup = if t_conc > 0, do: Float.round(t_seq / t_conc, 2), else: 0.0

        resultados =
          Precios.precios_concurrente(productos)
          |> Enum.map(fn {nombre, precio} -> {nombre, Float.round(precio, 2)} end)

        payload = %{
          t_seq: t_seq,
          t_conc: t_conc,
          speedup: speedup,
          resultados: resultados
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

NodoServidorPrecios.main()

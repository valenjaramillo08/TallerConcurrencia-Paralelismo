Code.require_file("sucursal.ex", __DIR__)
Code.require_file("reporte.exs",  __DIR__)
Code.require_file("benchmark.ex", __DIR__)

defmodule NodoServidorReportes do
  @nombre_proceso :servicio_reportes

  def main do
    IO.puts("SERVIDOR node() = #{inspect(node())}")
    Process.register(self(), @nombre_proceso)
    IO.puts("SERVIDOR: proceso registrado como #{@nombre_proceso}")
    loop()
  end

  defp loop do
    receive do
      {from, :run} ->
        sucursales = Reporte.lista_sucursales()

        t_seq  = Benchmark.determinar_tiempo_ejecucion({Reporte, :reporte_secuencial,  [sucursales]})
        t_conc = Benchmark.determinar_tiempo_ejecucion({Reporte, :reporte_concurrente, [sucursales]})
        speed  = if t_conc > 0, do: Float.round(t_seq / t_conc, 2), else: 0.0

        resultado = Reporte.reporte_concurrente(sucursales)

        payload = %{
          t_seq: t_seq,
          t_conc: t_conc,
          speedup: speed,
          resultado: resultado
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

NodoServidorReportes.main()

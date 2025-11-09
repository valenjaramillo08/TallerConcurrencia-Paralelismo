defmodule NodoServidorPreparar do
  Code.require_file("preparar.exs", _DIR_)
  @nombre_proceso :servicio_preparar

  def main do
    IO.puts("SERVIDOR node() = #{inspect(node())}")
    Process.register(self(), @nombre_proceso)
    IO.puts("SERVIDOR: proceso registrado como #{@nombre_proceso}")
    loop()
  end

  defp loop do
    receive do
      {from, :run} ->
        # Toda la lógica y benchmark ocurren en el SERVIDOR
        ordenes = Preparar.lista_ordenes()

        t_seq =
          Benchmark.determinar_tiempo_ejecucion({Preparar, :preparacion_secuencial, [ordenes]})

        t_conc =
          Benchmark.determinar_tiempo_ejecucion({Preparar, :preparacion_concurrente, [ordenes]})

        speedup =
          Benchmark.calcular_speedup(t_conc, t_seq)
          |> Float.round(2)

        ranking_seq = Preparar.preparacion_secuencial(ordenes)
        ranking_conc = Preparar.preparacion_concurrente(ordenes)

        payload = %{
          t_seq: t_seq,
          t_conc: t_conc,
          speedup: speedup,
          msg: Benchmark.generar_mensaje(t_conc, t_seq),
          ranking_seq: ranking_seq,
          ranking_conc: ranking_conc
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

NodoServidorPreparar.main()

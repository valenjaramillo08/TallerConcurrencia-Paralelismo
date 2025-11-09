
Code.require_file("resenias.ex", __DIR__)
Code.require_file("benchmark.ex", __DIR__)
Code.require_file("trabajo.exs", __DIR__)

defmodule NodoServidorResenias do
  @nombre_proceso :servicio_resenias

  def main do
    IO.puts("SERVIDOR node() = #{inspect(node())}")
    Process.register(self(), @nombre_proceso)
    IO.puts("SERVIDOR: proceso registrado como #{@nombre_proceso}")
    loop()
  end

  defp loop do
    receive do
      {from, :run} ->
        rese = Trabajo.lista_reseñas()

        t_seq =
          Benchmark.determinar_tiempo_ejecucion({Trabajo, :resenias_secuencial, [rese]})

        t_conc =
          Benchmark.determinar_tiempo_ejecucion({Trabajo, :resenias_concurrente, [rese]})

        speedup =
          Benchmark.calcular_speedup(t_conc, t_seq)
          |> Float.round(2)

        ranking_seq = Trabajo.resenias_secuencial(rese)
        ranking_conc = Trabajo.resenias_concurrente(rese)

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

NodoServidorResenias.main()

defmodule Preparar do



  def preparar(%Orden{id: _id, item: item, prep_ms: ms}) do
    :timer.sleep(ms)
    {item, ms}
  end

  def preparacion_secuencial(ordenes) do
    ordenes
    |> Enum.map(&preparar/1)
    |> Enum.sort_by(fn {_item, prep_ms} -> prep_ms end)
  end

  def preparacion_concurrente(ordenes) do
    ordenes
    |> Enum.map(fn orden -> Task.async(fn -> preparar(orden) end) end)
    |> Task.await_many(:infinity)
    |> Enum.sort_by(fn {_item, tiempo} -> tiempo end)
  end

  def lista_ordenes() do
    [
      %Orden{id: 0, item: "limonada",  prep_ms: 1200},
      %Orden{id: 1, item: "cafe",      prep_ms: 1000},
      %Orden{id: 2, item: "chocolate", prep_ms: 1300}
    ]
  end

  def iniciar do
    ordenes = lista_ordenes()

    tiempo_secuencial =
      Benchmark.determinar_tiempo_ejecucion({__MODULE__, :preparacion_secuencial, [ordenes]})

    tiempo_concurrente =
      Benchmark.determinar_tiempo_ejecucion({__MODULE__, :preparacion_concurrente, [ordenes]})

    speedup =
      Benchmark.calcular_speedup(tiempo_concurrente, tiempo_secuencial)
      |> Float.round(2)

    IO.puts("\n==== RESULTADOS ====")
    IO.puts("Tiempo Secuencial:  #{tiempo_secuencial} μs (#{Float.round(tiempo_secuencial/1000, 2)} ms)")
    IO.puts("Tiempo Concurrente: #{tiempo_concurrente} μs (#{Float.round(tiempo_concurrente/1000, 2)} ms)")
    IO.puts("Speedup: #{speedup}× (concurrente vs secuencial)\n")

    # Mensaje generado por tu Benchmark (lo dejamos igual)
    msg = Benchmark.generar_mensaje(tiempo_concurrente, tiempo_secuencial)
    IO.puts(msg)

    IO.puts("\nRanking SECUENCIAL (por ms asc):")
    ranking_seq = preparacion_secuencial(ordenes)
    Enum.each(ranking_seq, fn {item, prep_ms} ->
      IO.puts("  #{item} - #{prep_ms} ms")
    end)

    IO.puts("\nRanking CONCURRENTE (por ms asc):")
    ranking_conc = preparacion_concurrente(ordenes)
    Enum.each(ranking_conc, fn {item, prep_ms} ->
      IO.puts("  #{item} - #{prep_ms} ms")
    end)

    IO.puts("\nSimulación terminada.\n")
  end
end
Preparar.iniciar()

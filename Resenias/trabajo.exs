defmodule Trabajo do
  @stopwords ~w(de la el los las un una unos unas en y o a por con sin que se su sus del al lo le les es son muy ya no si bien también como para sobre este esta ese esa aquel aquella)

  def limpiar(%Resenia{id: id, texto: texto}) do
    pasos = [:minusculas, :sin_tildes, :sin_stopwords]

    total_tiempo =
      Enum.reduce(pasos, 0, fn paso, acc ->
        ms = :rand.uniform(11) + 4
        :timer.sleep(ms)
        IO.puts("Reseña #{id} - Paso #{paso} tomó #{ms} ms")
        acc + ms
      end)

    resumen =
      texto
      |> String.downcase()
      |> String.normalize(:nfd)

      |> String.replace(~r/\p{M}/u, "")
     
      |> String.split(~r/\W+/, trim: true)
      |> Enum.reject(&(&1 in @stopwords))
      |> Enum.join(" ")

    {id, resumen}
  end

  def resenias_secuencial(resenias) do
    resenias
    |> Enum.map(&limpiar/1)
    |> Enum.sort_by(fn {_id, texto} -> texto end)
  end

  def resenias_concurrente(resenias) do
    resenias
    |> Enum.map(fn t -> Task.async(fn -> limpiar(t) end) end)
    |> Task.await_many(:infinity)
    |> Enum.sort_by(fn {_id, texto} -> texto end)
  end

  def lista_reseñas do
    [
      %Resenia{id: 888, texto: "valentina oroZco Jaramillo"},
      %Resenia{id: 999, texto: "no SE"},
      %Resenia{id: 0,   texto: "Hola"}
    ]
  end

  def iniciar do
    resenias = lista_reseñas()

    tiempo_secuencial =
      Benchmark.determinar_tiempo_ejecucion({Trabajo, :resenias_secuencial, [resenias]})

    tiempo_concurrente =
      Benchmark.determinar_tiempo_ejecucion({Trabajo, :resenias_concurrente, [resenias]})

    speedup =
      Benchmark.calcular_speedup(tiempo_concurrente, tiempo_secuencial)
      |> Float.round(2)

    IO.puts("RESULTADOS:")
    IO.puts("Tiempo Secuencial:  #{tiempo_secuencial} μs (#{Float.round(tiempo_secuencial/1000, 2)} ms)")
    IO.puts("Tiempo Concurrente: #{tiempo_concurrente} μs (#{Float.round(tiempo_concurrente/1000, 2)} ms)")
    IO.puts("Speedup: #{speedup}x (concurrente vs secuencial)\n")

    msg = Benchmark.generar_mensaje(tiempo_concurrente, tiempo_secuencial)
    IO.puts(msg)

    IO.puts("\nRanking SECUENCIAL (alfabético por resumen):")
    for {id, resumen} <- resenias_secuencial(resenias) do
      IO.puts("  #{id} - #{resumen}")
    end

    IO.puts("\nRanking CONCURRENTE (alfabético por resumen):")
    for {id, resumen} <- resenias_concurrente(resenias) do
      IO.puts("  #{id} - #{resumen}")
    end

    IO.puts("\nSimulación terminada.\n")
  end
end
Trabajo.iniciar()

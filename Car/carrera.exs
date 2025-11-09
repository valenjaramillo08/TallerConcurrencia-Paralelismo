defmodule Carrera do
  @vueltas 3

  def simular_carrera(%Car{piloto: piloto, vuelta_ms: vms, pit_ms: pms}) do
    total_vueltas =
      Enum.reduce(1..@vueltas, 0, fn _, acc ->
        :timer.sleep(vms)
        acc + vms
      end)

    tiempo_total = total_vueltas + pms
    {piloto, tiempo_total}
  end

  # Secuencial
  def carrera_secuencial(autos) do
    autos
    |> Enum.map(&simular_carrera/1)
    |> Enum.sort_by(fn {_piloto, tiempo} -> tiempo end)   # menor tiempo primero
  end

  # Concurrente
  def carrera_concurrente(autos) do
    autos
    |> Enum.map(fn auto -> Task.async(fn -> simular_carrera(auto) end) end)
    |> Task.await_many()
    |> Enum.sort_by(fn {_piloto, tiempo} -> tiempo end)
  end

  # Lista de autos
  def lista_autos do
    [
      %Car{id: 1, piloto: "Hamilton",   vuelta_ms: 800, pit_ms: 400},
      %Car{id: 2, piloto: "Verstappen", vuelta_ms: 750, pit_ms: 300},
      %Car{id: 3, piloto: "Alonso",     vuelta_ms: 820, pit_ms: 500},
      %Car{id: 4, piloto: "Leclerc",    vuelta_ms: 790, pit_ms: 350}
    ]
  end


  def iniciar do
    autos = lista_autos()


    t_seq_us =
      Benchmark.determinar_tiempo_ejecucion({__MODULE__, :carrera_secuencial, [autos]})

    t_conc_us =
      Benchmark.determinar_tiempo_ejecucion({__MODULE__, :carrera_concurrente, [autos]})


    speedup = Benchmark.calcular_speedup(t_conc_us, t_seq_us) |> Float.round(2)


    IO.puts("\n==== RESULTADOS CARRERA ====")
    IO.puts("Tiempo Secuencial:  #{t_seq_us} μs (#{Float.round(t_seq_us/1000, 2)} ms)")
    IO.puts("Tiempo Concurrente: #{t_conc_us} μs (#{Float.round(t_conc_us/1000, 2)} ms)")
    IO.puts("Speedup: #{speedup}x (concurrente vs secuencial)\n")


    msg = Benchmark.generar_mensaje(t_conc_us, t_seq_us)
    IO.puts(msg)


    IO.puts("\nRanking SECUENCIAL (por tiempo asc):")
    ranking_seq = carrera_secuencial(autos)
    Enum.each(ranking_seq, fn {piloto, tiempo} ->
      IO.puts("  #{piloto} - #{tiempo} ms")
    end)

    IO.puts("\nRanking CONCURRENTE (por tiempo asc):")
    ranking_conc = carrera_concurrente(autos)
    Enum.each(ranking_conc, fn {piloto, tiempo} ->
      IO.puts("  #{piloto} - #{tiempo} ms")
    end)

    IO.puts("\nSimulación terminada.\n")
  end
end

Carrera.iniciar()

Code.require_file("benchmark.ex", _DIR_)

defmodule Backoffice do

  def ejecutar(tarea) do
    :timer.sleep(
      case tarea do
        :reindex -> Enum.random(3000..5000)
        :purge_cache -> Enum.random(2000..4000)
        :build_sitemap -> Enum.random(1500..3000)
        :optimize_db -> Enum.random(3500..6000)
        _ -> Enum.random(1000..2000)
      end
    )

    case tarea do
      :reindex ->
        {tarea, "OK: índice reconstruido"}

      :purge_cache ->
        {tarea, "OK: caché purgada"}

      :build_sitemap ->
        {tarea, "OK: sitemap generado"}

      :optimize_db ->
        {tarea, "OK: mantenimiento de BD completado"}

      _ ->
        {tarea, "OK: tarea ejecutada"}
    end
  end


  def ejecutar_secuencial(tareas) do
    Enum.map(tareas, &ejecutar/1)
  end


  def ejecutar_concurrente(tareas) do
    tareas
    |> Enum.map(fn tarea ->
      Task.async(fn -> ejecutar(tarea) end)
    end)
    |> Task.await_many(:infinity)
  end


  def lista_tareas do
    [
      :reindex,
      :purge_cache,
      :build_sitemap,
      :optimize_db
    ]
  end


  def iniciar do
    tareas = lista_tareas()

    IO.puts("\nEjecución de #{length(tareas)} tareas de backoffice...\n")

    tiempo_seq =
      Benchmark.determinar_tiempo_ejecucion({Backoffice, :ejecutar_secuencial, [tareas]})

    tiempo_conc =
      Benchmark.determinar_tiempo_ejecucion({Backoffice, :ejecutar_concurrente, [tareas]})

    speedup = tiempo_seq / tiempo_conc

    resultado = Backoffice.ejecutar_concurrente(tareas)

    IO.puts("\nResultados:")
    Enum.each(resultado, fn {tarea, estado} ->
      IO.puts(" #{inspect(tarea)} => #{estado}")
    end)

    IO.puts("\nEjecución secuencial: #{Float.round(tiempo_seq / 1_000_000, 3)} s")
    IO.puts("Ejecución concurrente: #{Float.round(tiempo_conc / 1_000_000, 3)} s")
    IO.puts("Speedup: #{Float.round(speedup, 2)}x\n")
  end
end

Backoffice.iniciar()

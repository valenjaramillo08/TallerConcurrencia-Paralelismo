defmodule PreparacionPaquetes do
  alias Paquete

  # --- 0) Costos simulados por paso (ms) ---
  defp costo_etiquetar(_peso), do: Enum.random(5..12)
  defp costo_pesar(peso_kg) do
    # base 8..15 + pequeño costo por peso (1 ms por cada 2 kg aprox.)
    Enum.random(8..15) + div(round(peso_kg), 2)
  end
  defp costo_embalar(_peso),   do: Enum.random(10..18)
  defp costo_acolchado(_peso), do: Enum.random(12..22) # solo frágiles

  # --- 1) Trabajo por paquete ---
  # Devuelve {id, listo_en_ms}
  def preparar(%Paquete{id: id, peso: peso, fragil: fragil?}) do
    t0 = System.monotonic_time(:millisecond)

    :timer.sleep(costo_etiquetar(peso))
    :timer.sleep(costo_pesar(peso))

    # 2–3 sleeps según flags:
    if fragil? do
      :timer.sleep(costo_acolchado(peso))  # tercer sleep
    else
      # no frágil: “embalar” computado dentro del flujo estándar (2 sleeps totales)
      :timer.sleep(costo_embalar(peso))    # puedes comentar esta línea si quieres EXACTO 2 sleeps
    end

    t1 = System.monotonic_time(:millisecond)
    {id, t1 - t0}
  end

  # --- 2) Secuencial ---
  def preparar_secuencial(paquetes) do
    paquetes
    |> Enum.map(&preparar/1)                     # {id, listo_en_ms}
    |> Enum.sort_by(fn {_id, ms} -> ms end)      # opcional: menor tiempo primero
  end

  # --- 3) Concurrente (un paquete = un job) ---
  def preparar_concurrente(paquetes) do
    paquetes
    |> Task.async_stream(&preparar/1,
         max_concurrency: System.schedulers_online(),
         timeout: :infinity
       )
    |> Enum.map(fn {:ok, r} -> r end)            # r = {id, listo_en_ms}
    |> Enum.sort_by(fn {_id, ms} -> ms end)
  end

  # --- 4) Datos de ejemplo ---
  def lista_paquetes do
    [
      %Paquete{id: 101, peso: 3,  fragil: false},
      %Paquete{id: 202, peso: 7,  fragil: true},
      %Paquete{id: 303, peso: 1,  fragil: false},
      %Paquete{id: 404, peso: 12, fragil: true},
      %Paquete{id: 505, peso: 5,  fragil: false}
    ]
  end

  # --- 5) Orquestador (usa tu Benchmark intacto) ---
  def iniciar do
    paquetes = lista_paquetes()

    t_sec  = Benchmark.determinar_tiempo_ejecucion({__MODULE__, :preparar_secuencial,  [paquetes]})
    t_conc = Benchmark.determinar_tiempo_ejecucion({__MODULE__, :preparar_concurrente, [paquetes]})

    speedup =
      Benchmark.calcular_speedup(t_conc, t_sec)
      |> Float.round(2)

    IO.puts("Preparación de paquetes (logística) — 2–3 sleeps según fragilidad")
    IO.puts("Tiempo secuencial:  #{t_sec} μs (#{Float.round(t_sec/1000, 1)} ms)")
    IO.puts("Tiempo concurrente: #{t_conc} μs (#{Float.round(t_conc/1000, 1)} ms)")
    IO.puts("Speedup: #{speedup}x (concurrente vs secuencial)\n")

    IO.puts("— Detalle secuencial —")
    for {id, ms} <- preparar_secuencial(paquetes) do
      IO.puts("Paquete #{id}: listo en #{ms} ms")
    end

    IO.puts("\n— Detalle concurrente —")
    for {id, ms} <- preparar_concurrente(paquetes) do
      IO.puts("Paquete #{id}: listo en #{ms} ms")
    end

    msg = Benchmark.generar_mensaje(t_conc, t_sec)
    IO.puts("\n" <> msg)
  end
end

# Ejecuta automáticamente si corres como script:
PreparacionPaquetes.iniciar()

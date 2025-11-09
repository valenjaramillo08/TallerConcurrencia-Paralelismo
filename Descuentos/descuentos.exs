defmodule Descuentos do
  alias Item
  alias Carrito


  defp descuentos_categoria do
    %{
      "ropa"  => 0.10, 
      "tenis" => 0.05
    }
  end


  defp subtotal_normal(items) do
    Enum.reduce(items, 0.0, fn %Item{precio: p, cantidad: q}, acc ->
      acc + p * q
    end)
  end

  defp descuento_2x1(items) do
    Enum.reduce(items, 0.0, fn %Item{precio: p, cantidad: q}, acc ->
      pagar = div(q + 1, 2)
      acc + p * pagar
    end)
  end


  defp descuento_por_categoria(items) do
    tabla = descuentos_categoria()

    Enum.reduce(items, 0.0, fn %Item{categoria: c, precio: p, cantidad: q}, acc ->
      pct = Map.get(tabla, c, 0.0)
      acc + (p * (1.0 - pct)) * q
    end)
  end


  defp aplicar_cupon(total, nil), do: total
  defp aplicar_cupon(total, {:porcentaje, p}) when is_number(p) and p >= 0 do
    max(total * (1.0 - p), 0.0)
  end
  defp aplicar_cupon(total, {:monto, m}) when is_number(m) and m >= 0 do
    max(total - m, 0.0)
  end


  def total_con_descuentos(%Carrito{id: id, items: items, cupon: cupon}) do
    :timer.sleep(Enum.random(5..15))

    base     = subtotal_normal(items)
    tot_bogo = descuento_2x1(items)
    tot_cat  = descuento_por_categoria(items)
    tot_cup  = aplicar_cupon(base, cupon)

    {regla, mejor_total} =
      [
        {:ninguno,   base},
        {:bogo,      tot_bogo},
        {:categoria, tot_cat},
        {:cupon,     tot_cup}
      ]
      |> Enum.min_by(fn {_r, total} -> total end)

    {id, Float.round(mejor_total, 2), regla}
  end


  def totales_secuencial(carritos) do
    carritos
    |> Enum.map(&total_con_descuentos/1)
    |> Enum.sort_by(fn {_id, total, _regla} -> -total end)
  end


  def totales_concurrente(carritos) do
    carritos
    |> Task.async_stream(&total_con_descuentos/1,
         max_concurrency: System.schedulers_online(),
         timeout: :infinity
       )
    |> Enum.map(fn {:ok, r} -> r end)
    |> Enum.sort_by(fn {_id, total, _regla} -> -total end)
  end


  def lista_carritos do
    [
      %Carrito{
        id: 1,
        cupon: {:porcentaje, 0.15},
        items: [
          %Item{categoria: "ropa",  precio: 50.0, cantidad: 3},
          %Item{categoria: "otros", precio: 25.0, cantidad: 2}
        ]
      },
      %Carrito{
        id: 2,
        cupon: {:monto, 10.0},
        items: [
          %Item{categoria: "tenis", precio: 80.0, cantidad: 1},
          %Item{categoria: "otros", precio: 10.0, cantidad: 5}
        ]
      },
      %Carrito{
        id: 3,
        cupon: nil,
        items: [
          %Item{categoria: "ropa",  precio: 40.0, cantidad: 4},
          %Item{categoria: "otros", precio: 12.0, cantidad: 3}
        ]
      }
    ]
  end


  defp etiqueta_regla(:ninguno),   do: "sin descuento"
  defp etiqueta_regla(:bogo),      do: "2x1 "
  defp etiqueta_regla(:categoria), do: "% por categoría"
  defp etiqueta_regla(:cupon),     do: "cupón aplicado"
  defp etiqueta_regla(otra),       do: to_string(otra)

  def iniciar do
    carritos = lista_carritos()

    t_sec  = Benchmark.determinar_tiempo_ejecucion({__MODULE__, :totales_secuencial,  [carritos]})
    t_conc = Benchmark.determinar_tiempo_ejecucion({__MODULE__, :totales_concurrente, [carritos]})

    speedup =
      Benchmark.calcular_speedup(t_conc, t_sec)
      |> Float.round(2)

    IO.puts("Totales con mejor descuento (una sola regla):")
    IO.puts("Tiempo secuencial:  #{t_sec} μs (#{Float.round(t_sec/1000, 1)} ms)")
    IO.puts("Tiempo concurrente: #{t_conc} μs (#{Float.round(t_conc/1000, 1)} ms)")
    IO.puts("Speedup: #{speedup}x (concurrente vs secuencial)\n")

    IO.puts("— Detalle por carrito (secuencial) —")
    for {id, total, regla} <- totales_secuencial(carritos) do
      IO.puts("Carrito #{id}: $#{total}  |  regla aplicada: #{etiqueta_regla(regla)}")
    end

    IO.puts("\n— Detalle por carrito (concurrente) —")
    for {id, total, regla} <- totales_concurrente(carritos) do
      IO.puts("Carrito #{id}: $#{total}  |  regla aplicada: #{etiqueta_regla(regla)}")
    end

    msg = Benchmark.generar_mensaje(t_conc, t_sec)
    IO.puts("\n" <> msg)
  end
end

Descuentos.iniciar()

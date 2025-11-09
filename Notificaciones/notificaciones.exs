defmodule Notificaciones do
  alias Notif


  defp costo_por_canal(:push),  do: Enum.random(5..15)
  defp costo_por_canal(:email), do: Enum.random(15..30)
  defp costo_por_canal(:sms),   do: Enum.random(10..25)
  defp costo_por_canal(_),      do: Enum.random(5..15)


  def enviar(%Notif{canal: canal, usuario: user, plantilla: _tpl}) do
    :timer.sleep(costo_por_canal(canal))
    {"Enviada a user #{user} (canal #{canal})", user, canal}
  end


  def envios_secuencial(notifs) do
    notifs
    |> Enum.map(&enviar/1)

    |> Enum.sort_by(fn {_msg, user, _canal} -> user end)
  end


  def envios_concurrente(notifs) do
    notifs
    |> Task.async_stream(&enviar/1,
         max_concurrency: System.schedulers_online(),
         timeout: :infinity
       )
    |> Enum.map(fn {:ok, r} -> r end)
    |> Enum.sort_by(fn {_msg, user, _canal} -> user end)
  end


  def lista_notifs do
    [
      %Notif{canal: :push,  usuario: "valentina", plantilla: "promo_fin_de_semana"},
      %Notif{canal: :email, usuario: "mateo",     plantilla: "bienvenida"},
      %Notif{canal: :sms,   usuario: "andrea",    plantilla: "codigo_2FA"},
      %Notif{canal: :email, usuario: "carlos",    plantilla: "recuperar_password"},
      %Notif{canal: :push,  usuario: "laura",     plantilla: "actualizacion_app"}
    ]
  end

  def iniciar do
    notifs = lista_notifs()

    t_sec  = Benchmark.determinar_tiempo_ejecucion({__MODULE__, :envios_secuencial,  [notifs]})
    t_conc = Benchmark.determinar_tiempo_ejecucion({__MODULE__, :envios_concurrente, [notifs]})

    speedup =
      Benchmark.calcular_speedup(t_conc, t_sec)
      |> Float.round(2)

    IO.puts("Envío de notificaciones (simulado):")
    IO.puts("Tiempo secuencial:  #{t_sec} μs (#{Float.round(t_sec/1000, 1)} ms)")
    IO.puts("Tiempo concurrente: #{t_conc} μs (#{Float.round(t_conc/1000, 1)} ms)")
    IO.puts("Speedup: #{speedup}x (concurrente vs secuencial)\n")

    IO.puts("— Detalle secuencial —")
    for {msg, _user, _canal} <- envios_secuencial(notifs), do: IO.puts(msg)

    IO.puts("\n— Detalle concurrente —")
    for {msg, _user, _canal} <- envios_concurrente(notifs), do: IO.puts(msg)

    msg = Benchmark.generar_mensaje(t_conc, t_sec)
    IO.puts("\n" <> msg)
  end
end

Notificaciones.iniciar()

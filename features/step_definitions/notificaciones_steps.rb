Dado('que existe la actividad {string} de {int} participantes con {int} cancha') do |nombre, participantes, cantidad_canchas|
  crear_actividad_con_canchas(
    nombre:,
    participantes:,
    cantidad_canchas:
  )
end

Cuando('el usuario {string} se une a la reserva abierta para {string} el {string} a las {string}') do |username, actividad_nombre, fecha, horario|
  actividad = buscar_actividad_por_nombre(actividad_nombre)
  usuario = obtener_usuario_por_username(username)
  unirse_a_reserva_abierta(usuario[:id], actividad[:id], fecha, horario)
end

Entonces('se notifica al usuario {string} que se completó la reserva abierta para {string} el {string} a las {string}') do |username, actividad_nombre, fecha, horario|
  get '/notificaciones?estado=pendiente'
  expect(last_response.status).to eq(200)
  notificaciones = JSON.parse(last_response.body, symbolize_names: true)

  notificacion = notificaciones.find do |n|
    # Validar tipo esperado
    n[:tipo] == 'reserva_abierta_completada' &&
      # Validar reserva asociada
      n[:reserva][:actividad][:nombre] == actividad_nombre &&
      n[:reserva][:fecha] == formatear_fecha_visible_a_iso(fecha) &&
      n[:reserva][:horario] == horario &&
      # Validar destinatario solicitado
      n[:usuario][:username] == username
  end

  expect(notificacion).not_to be_nil
end

Entonces('se notifica al usuario {string} que se canceló la reserva abierta para {string} el {string} a las {string}') do |username, actividad_nombre, fecha, horario|
  get '/notificaciones?estado=pendiente'
  expect(last_response.status).to eq(200)
  notificaciones = JSON.parse(last_response.body, symbolize_names: true)

  notificacion = notificaciones.find do |n|
    # Validar tipo esperado
    n[:tipo] == 'reserva_abierta_cancelada' &&
      # Validar reserva asociada
      n[:reserva][:actividad][:nombre] == actividad_nombre &&
      n[:reserva][:fecha] == formatear_fecha_visible_a_iso(fecha) &&
      n[:reserva][:horario] == horario &&
      # Validar destinatario solicitado
      n[:usuario][:username] == username
  end

  expect(notificacion).not_to be_nil
end

def crear_reserva_recurrente_para_usuario(usuario_id, nombre_actividad, dia, horario)
  @actividad = buscar_actividad_por_nombre(nombre_actividad)

  post '/reservas-recurrentes', {
    actividad_id: @actividad.id,
    dia: obtener_dia_id_interno(dia),
    horario:,
    usuario_id:
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }

  expect(last_response.status).to eq(201)
end

def crear_reserva_para_usuario(usuario_id, nombre_actividad, fecha, horario)
  actividad = buscar_actividad_por_nombre(nombre_actividad)

  post '/reservas', {
    actividad_id: actividad.id,
    fecha: formatear_fecha_visible_a_iso(fecha),
    horario:,
    usuario_id:
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }

  expect(last_response.status).to eq(201)
end

Cuando('hago una reserva recurrente para la actividad {string} los {string} a las {string}') do |nombre_actividad, dia, horario|
  crear_reserva_recurrente_para_usuario(@usuario_id, nombre_actividad, dia, horario)
end

Entonces('veo la reserva recurrente para {string} los {string} a las {string} con próxima fecha {string}') do |_nombre_actividad, dia, horario, proxima_fecha|
  reserva_recurrente = JSON.parse(last_response.body, symbolize_names: true)
  expect(reserva_recurrente[:actividad_id]).to eq(@actividad.id)
  expect(reserva_recurrente[:dia]).to eq(obtener_dia_id_interno(dia))
  expect(reserva_recurrente[:horario]).to eq(horario)
  expect(reserva_recurrente[:proxima_fecha]).to eq(proxima_fecha)
end

Cuando('el usuario {string} hace una reserva recurrente para {string} los {string} a las {string}') do |username, nombre_actividad, dia, horario|
  usuario = obtener_usuario_por_username(username)
  crear_reserva_recurrente_para_usuario(usuario.id, nombre_actividad, dia, horario)
end

Cuando('el usuario {string} hace una reserva para {string} los {string} a las {string}') do |username, nombre_actividad, fecha, horario|
  usuario = obtener_usuario_por_username(username)
  crear_reserva_para_usuario(usuario.id, nombre_actividad, fecha, horario)
end

Dado('que el usuario {string} hizo una reserva para {string} el {string} a las {string}') do |username, nombre_actividad, fecha, horario|
  usuario = obtener_usuario_por_username(username)
  crear_reserva_para_usuario(usuario.id, nombre_actividad, fecha, horario)
end

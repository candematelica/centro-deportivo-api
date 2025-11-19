def crear_reserva_recurrente_para_usuario(usuario_id, nombre_actividad, dia, horario)
  @actividad = buscar_actividad_por_nombre(nombre_actividad)

  post '/reservas-recurrentes', {
    actividad_id: @actividad.id,
    dia_semana: obtener_dia_id_interno(dia),
    horario:,
    usuario_id:
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

def crear_reserva_para_usuario(usuario_id, nombre_actividad, fecha, horario)
  actividad = buscar_actividad_por_nombre(nombre_actividad)
  @actividad_id = actividad.id
  @fecha = formatear_fecha_visible_a_iso(fecha)
  @horario = horario

  post '/reservas', {
    actividad_id: actividad.id,
    fecha: formatear_fecha_visible_a_iso(fecha),
    horario:,
    usuario_id:,
    tipo_reserva: 'cerrada'
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('hago una reserva recurrente para la actividad {string} los {string} a las {string}') do |nombre_actividad, dia, horario|
  crear_reserva_recurrente_para_usuario(@usuario_id, nombre_actividad, dia, horario)
end

Cuando('consulto mi historial de reservas recurrentes') do
  get "/usuarios/#{@usuario_id}/reservas-recurrentes"
  expect(last_response.status).to eq(200)
end

Entonces('veo la reserva recurrente para {string} los {string} a las {string} con próxima fecha {string}') do |nombre_actividad, dia, horario, proxima_fecha|
  actividad = buscar_actividad_por_nombre(nombre_actividad)
  reserva_recurrente = JSON.parse(last_response.body).find do |rr|
    rr['dia_semana'] == obtener_dia_id_interno(dia) &&
      rr['horario'] == horario &&
      rr['actividad']['id'] == actividad.id &&
      rr['proxima_fecha'] == formatear_fecha_visible_a_iso(proxima_fecha)
  end

  expect(reserva_recurrente).not_to be_nil
end

Cuando('el usuario {string} hace una reserva recurrente para {string} los {string} a las {string}') do |username, nombre_actividad, dia, horario|
  usuario = obtener_usuario_por_username(username)
  crear_reserva_recurrente_para_usuario(usuario.id, nombre_actividad, dia, horario)

  @rr_usuario = usuario
  @rr_actividad = buscar_actividad_por_nombre(nombre_actividad)
  @rr_dia = dia
  @rr_horario = horario
end

Cuando('el usuario {string} hace una reserva para {string} el {string} a las {string}') do |username, nombre_actividad, fecha, horario|
  usuario = obtener_usuario_por_username(username)
  crear_reserva_para_usuario(usuario.id, nombre_actividad, fecha, horario)
  @fecha = formatear_fecha_visible_a_iso(fecha)
  @usuario_id = usuario.id
  @horario = horario
  @actividad_id = buscar_actividad_por_nombre(nombre_actividad).id
end

Dado('que el usuario {string} hizo una reserva para {string} el {string} a las {string}') do |username, nombre_actividad, fecha, horario|
  usuario = obtener_usuario_por_username(username)
  crear_reserva_para_usuario(usuario.id, nombre_actividad, fecha, horario)
end

Entonces('se realiza la reserva recurrente exitosamente') do
  expect(last_response.status).to eq(201)
  reserva_recurrente = JSON.parse(last_response.body, symbolize_names: true)
  expect(reserva_recurrente).to have_key(:id)
  expect(reserva_recurrente[:actividad][:id]).to eq(@rr_actividad.id)
  expect(reserva_recurrente[:usuario][:id]).to eq(@rr_usuario.id)
  expect(reserva_recurrente[:dia_semana]).to eq(obtener_dia_id_interno(@rr_dia))
  expect(reserva_recurrente[:horario]).to eq(@rr_horario)
end

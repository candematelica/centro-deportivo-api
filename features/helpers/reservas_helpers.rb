def formatear_fecha_visible_a_date(fecha)
  Date.strptime(fecha, '%d-%m-%Y')
end

def formatear_fecha_visible_a_iso(fecha)
  formatear_fecha_visible_a_date(fecha).to_s
end

def crear_reserva_para_usuario(usuario_id, nombre_actividad, fecha, horario)
  actividad = buscar_actividad_por_nombre(nombre_actividad)
  @actividad_id = actividad[:id]
  @fecha = formatear_fecha_visible_a_iso(fecha)
  @horario = horario

  @response = faraday.post('/reservas', {
    actividad_id: actividad[:id],
    fecha: formatear_fecha_visible_a_iso(fecha),
    horario:,
    usuario_id:,
    tipo_reserva: 'cerrada'
  }.to_json, { 'CONTENT_TYPE' => 'application/json' })
end

def buscar_reserva(tipo, actividad_id, fecha, horario) # rubocop:disable Metrics/AbcSize Razón: test helper que busca reducir duplicación
  response = faraday.get '/reservas'
  expect(response.status).to eq(200)
  reservas = JSON.parse(response.body, symbolize_names: true)

  reservas.find do |reserva|
    reserva[:tipo] == tipo &&
      reserva[:actividad][:id] == actividad_id &&
      reserva[:fecha] == formatear_fecha_visible_a_iso(fecha) &&
      reserva[:horario] == horario
  end
end

def unirse_a_reserva_abierta(usuario_id, actividad_id, fecha, horario)
  reserva = buscar_reserva('abierta', actividad_id, fecha, horario)

  post "/reservas/#{reserva[:id]}/abiertas", {
    usuario_id:
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }

  expect(last_response.status).to eq(200)
end

def crear_reserva_abierta_para_usuario(usuario_id, actividad_id, fecha, horario)
  post '/reservas', {
    actividad_id:,
    fecha: formatear_fecha_visible_a_iso(fecha),
    horario:,
    usuario_id:,
    tipo_reserva: 'abierta'
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }

  expect(last_response.status).to eq(201)
end

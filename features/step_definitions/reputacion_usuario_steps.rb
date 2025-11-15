# rubocop:disable Metrics/AbcSize
def crear_cancha_y_reserva_para_usuario(usuario_id, id_actividad, horario)
  app.settings.provider_fecha.today = Date.new(2024, 7, 10)
  post '/canchas', { id_actividad: }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
  @cancha = JSON.parse(last_response.body, symbolize_names: true)

  post '/reservas', {
    usuario_id:,
    fecha: '2024-07-14',
    horario:,
    actividad_id: id_actividad
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }

  expect(last_response.status).to eq(201)
  @reserva = JSON.parse(last_response.body, symbolize_names: true)
end
# rubocop:enable Metrics/AbcSize

Dado('que he asistido {int} veces') do |asistencias_veces|
  app.settings.provider_fecha.now = Time.parse('10:00')

  post '/actividades', { nombre: 'Futbol', participantes: 2, precio: 1000.0 }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
  @actividad = JSON.parse(last_response.body, symbolize_names: true)
  (1..asistencias_veces).each do |i|
    horario = format('%02d:00', 10 + i)
    crear_cancha_y_reserva_para_usuario(@usuario_id, @actividad[:id], horario)
  end
end

Dado('he cancelado anticipadamente {int} veces') do |asistencias_veces|
  (1..asistencias_veces).each do |i|
    horario = format('%02d:00', 10 + i)
    crear_cancha_y_reserva_para_usuario(@usuario_id, @actividad[:id], horario)

    put "/reservas/#{@reserva[:id]}", {
      estado: 'cancelada'
    }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  end
end

Dado('he faltado {int} veces') do |asistencias_veces|
  (1..asistencias_veces).each do |i|
    horario = format('%02d:00', 10 + i)
    crear_cancha_y_reserva_para_usuario(@usuario_id, @actividad[:id], horario)

    app.settings.provider_fecha.today = Date.new(2024, 7, 16)
    put "/reservas/#{@reserva[:id]}/estado/ausente"
    expect(last_response.status).to eq(200)
  end
end

Cuando('consulto mi reputación') do
  # Dejamos pasar las reservas realizadas
  app.settings.provider_fecha.today = Date.new(2024, 7, 15)

  get "/usuarios/#{@usuario_id}"
  expect(last_response.status).to eq(200)
  @usuario = JSON.parse(last_response.body, symbolize_names: true)
end

Entonces('obtengo una reputación de {float} estrellas') do |reputacion|
  expect(@usuario[:reputacion]).to eq(reputacion)
end

Dado('que nunca he reservado') do
  # Un usuario nuevo no tiene reservas
end

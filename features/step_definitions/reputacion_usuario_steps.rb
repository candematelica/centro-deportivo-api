# rubocop:disable Metrics/AbcSize
def crear_cancha_y_reserva_para_usuario(usuario_id, id_actividad, horario, fecha = Date.new(2024, 7, 20))
  app.settings.proveedor_fecha.today = Date.parse(fecha.to_s) - 2
  post '/canchas', { id_actividad: }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
  @cancha = JSON.parse(last_response.body, symbolize_names: true)

  post '/reservas', {
    usuario_id:,
    fecha:,
    horario:,
    actividad_id: id_actividad,
    tipo_reserva: 'cerrada'
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
  @reserva = JSON.parse(last_response.body, symbolize_names: true)
end
# rubocop:enable Metrics/AbcSize
#
Dado('que he asistido {int} veces') do |asistencias_veces|
  app.settings.proveedor_fecha.now = Time.parse('10:00')

  post '/actividades', { nombre: 'Futbol', participantes: 2, precio: 1000.0 }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
  @actividad = JSON.parse(last_response.body, symbolize_names: true)
  (1..asistencias_veces).each do |i|
    horario = format('%02d:00', 10 + i)
    crear_cancha_y_reserva_para_usuario(@usuario_id, @actividad[:id], horario, Date.new(2025, 11, 10))
  end
end

Dado('he cancelado anticipadamente {int} veces') do |asistencias_veces|
  (1..asistencias_veces).each do |i|
    horario = format('%02d:00', 7 + i)
    crear_cancha_y_reserva_para_usuario(@usuario_id, @actividad[:id], horario, Date.new(2025, 11, 11))
    put "/reservas/#{@reserva[:id]}", {
      estado: 'cancelada'
    }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  end
end

Dado('he faltado {int} veces') do |inasistencias_veces|
  reservas_creadas = []
  (1..inasistencias_veces).each do |i|
    horario = format('%02d:00', 10 + i)
    crear_cancha_y_reserva_para_usuario(@usuario_id, @actividad[:id], horario, Date.new(2025, 11, 12))
    reservas_creadas << @reserva[:id] # Guardar el ID de cada reserva creada
  end

  app.settings.proveedor_fecha.today = Date.new(2025, 11, 12)
  reservas_creadas.each do |reserva_id|
    put "/reservas/#{reserva_id}/estado/ausente"
    expect(last_response.status).to eq(200)
  end
end

Cuando('consulto mi reputación') do
  app.settings.proveedor_fecha.today = Date.new(2025, 11, 18)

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

Dado('un usuario con una reputación de {float} estrellas') do |reputacion|
  @nombre_usuario = 'testuser'
  post '/usuarios', {
    email: 'test@example.com',
    nombre: 'Test User',
    username: @nombre_usuario
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
  @usuario = JSON.parse(last_response.body, symbolize_names: true)
  @usuario_id = @usuario[:id]
  post '/actividades', { nombre: 'Futbol', participantes: 2, precio: 1000.0 }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
  actividad = JSON.parse(last_response.body, symbolize_names: true)

  total_reservas = 10
  reservas_ausentes = ((5 - reputacion) * total_reservas / 5).to_i

  (1..total_reservas).each do |i|
    horario = format('%02d:00', 8 + i)
    crear_cancha_y_reserva_para_usuario(@usuario_id, actividad[:id], horario, Date.new(2025, 11, 10))
  end
  app.settings.proveedor_fecha.today = Date.new(2025, 11, 16)
  reservas = app.settings.centro_deportivo.obtener_reservas_de_usuario(@usuario_id)
  (0...reservas_ausentes).each do |i|
    put "/reservas/#{reservas[i].id}/estado/ausente"
    expect(last_response.status).to eq(200)
  end
end

Cuando('intenta reservar un turno') do
  post '/reservas', {
    usuario_id: @usuario_id,
    fecha: '2025-11-19',
    horario: '10:00',
    actividad_id: 1,
    tipo_reserva: 'cerrada'
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('obtiene un mensaje de error que me lo prohibe') do
  expect(last_response.status).to eq(400)
  error_response = JSON.parse(last_response.body, symbolize_names: true)
  expect(error_response[:error]).to eq('No es posible realizar la reserva por baja reputación.')
end

Dado('que he sido penalizado el día {string} teniendo {int} asistencias, {int} inasistencia y {int} cancelacion') do |_fecha, asistencias, inasistencias, _cancelaciones|
  post '/actividades', { nombre: 'Futbol', participantes: 2, precio: 1000.0 }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
  @actividad_id = JSON.parse(last_response.body, symbolize_names: true)[:id]
  (1..inasistencias).each do |i|
    horario = format('%02d:00', 10 + asistencias + i)
    crear_cancha_y_reserva_para_usuario(@usuario_id, @actividad_id, horario, Date.new(2025, 10, 20))

    app.settings.proveedor_fecha.today = Date.new(2025, 10, 22)
    app.settings.proveedor_fecha.now = Time.parse(horario)
    put "/reservas/#{@reserva[:id]}/estado/ausente"
    expect(last_response.status).to eq(200)
  end

  get "/usuarios/#{@usuario_id}"
  expect(last_response.status).to eq(200)
end

Cuando('transcurre un mes') do
  app.settings.proveedor_fecha.today = Date.new(2025, 11, 22)
  app.settings.proveedor_fecha.now = Time.parse('2025-11-22 10:00:00')
end

Y('mi reputación se reinicia') do
  get "/usuarios/#{@usuario_id}"
  expect(last_response.status).to eq(200)
  usuario_actualizado = JSON.parse(last_response.body, symbolize_names: true)
  expect(usuario_actualizado[:reputacion]).to eq(5.0)
end

Entonces('puedo realizar una reserva para {string} para el día {string} a las {string}') do |_actividad, fecha, horario|
  post '/reservas', { actividad_id: @actividad_id,
                      fecha: formatear_fecha_visible_a_iso(fecha),
                      horario:,
                      usuario_id: @usuario_id,
                      tipo_reserva: 'cerrada' }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
end

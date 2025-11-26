# rubocop:disable Metrics/AbcSize
def crear_usuario_con_reserva_para(nombre_actividad, fecha, horario)
  post '/usuarios', {
    nombre: 'Juan Perez',
    email: 'juan.perez@example.com',
    username: 'juanp',
    telegram_chat_id: '123456789'
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
  @usuario = JSON.parse(last_response.body, symbolize_names: true)
  @usuario_id = @usuario[:id]
  post '/actividades', { nombre: nombre_actividad, participantes: 2, precio: 1000.0 }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
  @actividad = JSON.parse(last_response.body, symbolize_names: true)

  post '/canchas', { id_actividad: @actividad[:id] }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)

  post '/reservas', {
    actividad_id: @actividad[:id],
    fecha: Date.strptime(fecha, '%d-%m-%Y').to_s,
    horario:,
    usuario_id: @usuario[:id],
    tipo_reserva: 'cerrada'
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  puts last_response.body
  expect(last_response.status).to eq(201)
  @reserva = JSON.parse(last_response.body, symbolize_names: true)
end
# rubocop:enable Metrics/AbcSize

Dado('que existe una reserva para la actividad {string} el {string} a las {string}') do |nombre_actividad, fecha, horario|
  crear_usuario_con_reserva_para(nombre_actividad, fecha, horario)
end

Cuando('confirmo la ausencia de esa reserva') do
  put "/reservas/#{@reserva[:id]}/estado/ausente"
  @reserva_actualizada = JSON.parse(last_response.body, symbolize_names: true)
end

Entonces('el estado de la reserva es {string}') do |string|
  expect(@reserva_actualizada[:estado]).to eq(string)
end

Entonces('no es posible confirmar la ausencia') do
  expect(last_response.status).to eq(400)
end

Dado('que realicé una reserva para la actividad {string} el {string} a las {string} y no asistí') do |nombre_actividad, fecha, horario|
  app.settings.proveedor_fecha.today = Date.strptime(fecha, '%d-%m-%Y')
  app.settings.proveedor_fecha.now = Time.parse("#{fecha} #{horario}")
  crear_usuario_con_reserva_para(nombre_actividad, fecha, horario)

  put "/reservas/#{@reserva[:id]}/estado/ausente"
  expect(last_response.status).to eq(200)
end

Dado('que realicé una reserva para la actividad {string} el {string} a las {string} y asistí') do |nombre_actividad, fecha, horario|
  app.settings.proveedor_fecha.today = Date.strptime(fecha, '%d-%m-%Y')
  app.settings.proveedor_fecha.now = Time.parse("#{fecha} #{horario}")
  crear_usuario_con_reserva_para(nombre_actividad, fecha, horario)

  fecha = Date.strptime(fecha, '%d-%m-%Y')
  app.settings.proveedor_fecha.today = fecha + 2
end

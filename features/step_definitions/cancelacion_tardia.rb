Dado('el usuario {string} con reputacion {float} a causa de {int} asistencias y {int} inasistencias') do |usuario, _reputacion, asistencias, inasistencias|
  post '/usuarios', {
    email: 'dani@gmail.com',
    nombre: usuario,
    username: usuario
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
  @usuario = JSON.parse(last_response.body, symbolize_names: true)
  @usuario_id = @usuario[:id]
  (1..asistencias).each do |i|
    horario = format('%02d:00', 10 + i)
    crear_cancha_y_reserva_para_usuario(@usuario_id, @actividad_id, horario, Date.new(2025, 11, 10))
  end
  (1..inasistencias).each do |i|
    horario = format('%02d:00', 10 + asistencias + i)
    crear_cancha_y_reserva_para_usuario(@usuario_id, @actividad_id, horario, Date.new(2025, 11, 10))
    app.settings.proveedor_fecha.today = Date.new(2025, 11, 10)
    app.settings.proveedor_fecha.now = Time.parse(horario)
    put "/reservas/#{@reserva[:id]}/estado/ausente"
    expect(last_response.status).to eq(200)
  end
  get "/usuarios/#{@usuario_id}"
  expect(last_response.status).to eq(200)
end

Dado('ha realizado una reserva cerrada para {string} para el día {string} a las {string}') do |_actividad, fecha, horario|
  app.settings.proveedor_fecha.today = formatear_fecha_visible_a_iso(fecha)
  post '/reservas', { actividad_id: @actividad_id,
                      fecha: formatear_fecha_visible_a_iso(fecha),
                      horario:,
                      usuario_id: @usuario_id,
                      tipo_reserva: 'cerrada' }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  puts "last_response body: #{last_response.body} "
  expect(last_response.status).to eq(201)
  @reserva = JSON.parse(last_response.body, symbolize_names: true)
end

Cuando('el usuario cancela su reserva el día {string} a las {string}') do |fecha_cancelacion, horario_cancelacion|
  app.settings.proveedor_fecha.today = formatear_fecha_visible_a_iso(fecha_cancelacion)
  app.settings.proveedor_fecha.now = Time.parse(horario_cancelacion)
  put "/reservas/#{@reserva[:id]}/estado/cancelada"
  expect(last_response.status).to eq(200)
end

Entonces('su reputación baja a {string} debido a que no canceló con anticipación') do |nueva_reputacion|
  get "/usuarios/#{@usuario_id}"
  expect(last_response.status).to eq(200)
  usuario_actualizado = JSON.parse(last_response.body, symbolize_names: true)
  expect(usuario_actualizado[:reputacion].to_s).to eq(nueva_reputacion)
end

Dado('que el usuario {string} ha realizado una reserva cerrada para {string} para el día {string} a las {string}') do |usuario, _actividad, fecha, horario|
  post '/usuarios', {
    email: 'dani@gmail.com',
    nombre: usuario,
    username: usuario
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
  usuario_creado = JSON.parse(last_response.body, symbolize_names: true)
  @usuario_id = usuario_creado[:id]
  post '/reservas', { actividad_id: @actividad_id,
                      fecha: formatear_fecha_visible_a_iso(fecha),
                      horario:,
                      usuario_id: @usuario_id,
                      tipo_reserva: 'cerrada' }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
  reserva_creada = JSON.parse(last_response.body, symbolize_names: true)
  @reserva_id = reserva_creada[:id]
end

Cuando('el día {string}  a las {string} cancela su turno exitosamente') do |fecha_cancelacion, horario_cancelacion|
  app.settings.proveedor_fecha.today = formatear_fecha_visible_a_iso(fecha_cancelacion)
  app.settings.proveedor_fecha.now = Time.parse("#{fecha_cancelacion} #{horario_cancelacion}")
  put "/reservas/#{@reserva_id}/estado/cancelada"
  expect(last_response.status).to eq(200)
end

Entonces('el turno para {string} del {string} a las {string} vuelve a estar disponible para nuevas reservas') do |_actividad, fecha, horario|
  get "/actividades/#{@actividad_id}/horarios-disponibles?fecha=#{formatear_fecha_visible_a_iso(fecha)}"
  horarios_disponibles = JSON.parse(last_response.body, symbolize_names: true)
  expect(horarios_disponibles).to include(horario)
end

Y('ha realizado una reserva recurrente para {string} para los días {string} a las {string}') do |_actividad, dia_semana, horario|
  app.settings.proveedor_fecha.today = Date.new(2025, 11, 6)
  post '/reservas-recurrentes', { actividad_id: @actividad_id,
                                  dia_semana:,
                                  horario:,
                                  usuario_id: @usuario_id }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
  reserva_recurrente = JSON.parse(last_response.body, symbolize_names: true)
  @reserva_recurrente_id = reserva_recurrente[:id]
end

Y('su próxima fecha es {string}') do |proxima_fecha|
  get "/usuarios/#{@usuario_id}/reservas-recurrentes"
  expect(last_response.status).to eq(200)
  reservas_recurrentes = JSON.parse(last_response.body, symbolize_names: true)
  @reserva_recurrente = reservas_recurrentes.find { |reserva| reserva[:id] == @reserva_recurrente_id }
  expect(@reserva_recurrente).not_to be_nil
  expect(@reserva_recurrente[:proxima_fecha]).to eq(formatear_fecha_visible_a_iso(proxima_fecha))
end

Cuando('el usuario cancela su reserva recurrente el día {string} a las {string}') do |fecha_cancelacion, horario_cancelacion|
  app.settings.proveedor_fecha.today = formatear_fecha_visible_a_iso(fecha_cancelacion)
  app.settings.proveedor_fecha.now = Time.parse(horario_cancelacion)
  put "/reservas-recurrentes/#{@reserva_recurrente[:id]}/estado/cancelada"
  expect(last_response.status).to eq(200)
end

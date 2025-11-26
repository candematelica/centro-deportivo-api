Dado('que existe un usuario registrado {string}') do |nombre_usuario|
  response = faraday.post('usuarios', {
    username: nombre_usuario,
    nombre: nombre_usuario,
    email: "#{nombre_usuario}@test.com"
  }.to_json, { 'CONTENT_TYPE' => 'application/json' })

  expect(response.status).to eq(201)
end

Dado('hoy es {string} y son las {string}') do |dia, hora|
  response = faraday.post('test/proveedores/fecha', {
    fecha_actual: formatear_fecha_visible_a_iso(dia),
    hora_actual: hora
  }.to_json, { 'CONTENT_TYPE' => 'application/json' })

  expect(response.status).to eq(200)
end

Dado('que existe la actividad {string} con {int} canchas') do |nombre_actividad, cantidad_canchas|
  obtener_o_crear_actividad_por_nombre(nombre_actividad, cantidad_canchas)
end

Entonces('se reserva exitosamente') do
  expect(@response.status).to eq(201)
  reserva = JSON.parse(@response.body, symbolize_names: true)
  expect(reserva).to have_key(:id)
  expect(reserva[:actividad_id]).to eq(@actividad_id)
  expect(reserva[:usuario_id]).to eq(@usuario_id)
  expect(reserva[:fecha]).to eq(@fecha.to_s)
  expect(reserva[:horario]).to eq(@horario)
end

Entonces('no se realiza la reserva') do
  expect(@response.status).to eq(400)
  error_response = JSON.parse(@response.body, symbolize_names: true)
  expect(error_response).to have_key(:error)
end

Dado('que existe la actividad {string} con 1 cancha') do |nombre_actividad|
  actividad = obtener_o_crear_actividad_por_nombre(nombre_actividad, 1)
  @actividad_id = actividad[:id]
end

Cuando('el usuario {string} hace una reserva para {string} a las {string} de la actividad {string}') do |username, fecha, horario, actividad|
  @horario = horario
  @fecha = formatear_fecha_visible_a_iso(fecha)
  @usuario_id = app.settings.centro_deportivo.usuarios.find { |u| u.username == username }.id
  @actividad_id = app.settings.centro_deportivo.buscar_actividades.find { |a| a.nombre == actividad }.id
  @response = faraday.post('reservas', { actividad_id: @actividad_id,
                                         fecha: @fecha,
                                         horario: @horario,
                                         usuario_id: @usuario_id,
                                         tipo_reserva: 'cerrada' }.to_json, { 'CONTENT_TYPE' => 'application/json' })
end

Dado('que el centro deportivo está configurado en el horario de {string} a {string} horas') do |string, string2|
  # De momento, esto no es configurable externamente.
end

Dado('que no existen reservas realizadas para el día {string}') do |string|
  # De inicio, no hay reservas.
end

Cuando('se consulta los turnos disponibles para la actividad {string} el día {string}') do |actividad, fecha|
  actividad_id = app.settings.centro_deportivo.buscar_actividades.find { |a| a.nombre == actividad }.id
  get("/actividades/#{actividad_id}/horarios-disponibles", { fecha: Date.strptime(fecha, '%d-%m-%Y') })
  expect(last_response.status).to eq(200)
  @turnos = JSON.parse(last_response.body, symbolize_names: true)
end

Entonces('el primer turno disponible es a las {string}') do |horario|
  expect(@turnos.first).to eq(horario)
end

Entonces('el último turno disponible es a las {string}') do |horario|
  expect(@turnos.last).to eq(horario)
end

Dado('que el centro deportivo tiene habilitado los dias {string}') do |_string|
  pending # Write code here that turns the phrase above into concrete actions
end

Dado('que hoy es {string} y son las {string}') do |dia, hora|
  response = faraday.post('test/proveedores/fecha', {
    fecha_actual: formatear_fecha_visible_a_iso(dia),
    hora_actual: hora
  }.to_json, { 'CONTENT_TYPE' => 'application/json' })

  expect(response.status).to eq(200)
end

Cuando('reservo un turno para {string} para el día {string} a las {string}') do |actividad, fecha, horario|
  @horario = horario
  @fecha = formatear_fecha_visible_a_iso(fecha)
  actividad_obj = app.settings.centro_deportivo.buscar_actividades.find { |a| a.nombre == actividad }
  @actividad_id = actividad_obj.id
  @usuario_id = 1
  @response = faraday.post('reservas', { actividad_id: @actividad_id,
                                         fecha: @fecha,
                                         horario: @horario,
                                         usuario_id: @usuario_id,
                                         tipo_reserva: 'cerrada' }.to_json, { 'CONTENT_TYPE' => 'application/json' })
end

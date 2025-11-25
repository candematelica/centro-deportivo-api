centro_deportivo = app.settings.centro_deportivo

Dado('que existe un usuario registrado {string}') do |nombre_usuario|
  post '/usuarios', {
    username: nombre_usuario,
    nombre: nombre_usuario,
    email: "#{nombre_usuario}@test.com"
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }

  expect(last_response.status).to eq(201)
end

Dado('hoy es {string} y son las {string}') do |dia, hora|
  response = Faraday.post('/test/proveedores/fecha', {
    fecha_actual: formatear_fecha_visible_a_iso(dia),
    hora_actual: hora
  }.to_json, { 'CONTENT_TYPE' => 'application/json' })

  expect(response.status).to eq(200)
end

Dado('que existe la actividad {string} con {int} canchas') do |nombre_actividad, cantidad_canchas|
  post '/actividades', { nombre: nombre_actividad, participantes: 2, precio: 100 }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
  actividad_id = JSON.parse(last_response.body, symbolize_names: true)[:id]
  (1..cantidad_canchas).each do |_i|
    post '/canchas', { id_actividad: actividad_id }.to_json, { 'CONTENT_TYPE' => 'application/json' }
    expect(last_response.status).to eq(201)
  end
end

Entonces('se reserva exitosamente') do
  expect(last_response.status).to eq(201)
  reserva = JSON.parse(last_response.body, symbolize_names: true)
  expect(reserva).to have_key(:id)
  expect(reserva[:actividad_id]).to eq(@actividad_id)
  expect(reserva[:usuario_id]).to eq(@usuario_id)
  expect(reserva[:fecha]).to eq(@fecha.to_s)
  expect(reserva[:horario]).to eq(@horario)
end

Entonces('no se realiza la reserva') do
  expect(last_response.status).to eq(400)
  error_response = JSON.parse(last_response.body, symbolize_names: true)
  expect(error_response).to have_key(:error)
end

Dado('que existe la actividad {string} con 1 cancha') do |nombre_actividad|
  post '/actividades', { nombre: nombre_actividad, participantes: 2, precio: 100 }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)

  @actividad_id = JSON.parse(last_response.body, symbolize_names: true)[:id]
  post '/canchas', { id_actividad: @actividad_id }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
end

Cuando('el usuario {string} hace una reserva para {string} a las {string} de la actividad {string}') do |username, fecha, horario, actividad|
  @horario = horario
  @fecha = formatear_fecha_visible_a_iso(fecha)
  @usuario_id = centro_deportivo.usuarios.find { |u| u.username == username }.id
  @actividad_id = centro_deportivo.buscar_actividades.find { |a| a.nombre == actividad }.id
  post '/reservas', { actividad_id: @actividad_id,
                      fecha: @fecha,
                      horario: @horario,
                      usuario_id: @usuario_id,
                      tipo_reserva: 'cerrada' }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Dado('que el centro deportivo está configurado en el horario de {string} a {string} horas') do |string, string2|
  # De momento, esto no es configurable externamente.
end

Dado('que no existen reservas realizadas para el día {string}') do |string|
  # De inicio, no hay reservas.
end

Cuando('se consulta los turnos disponibles para la actividad {string} el día {string}') do |actividad, fecha|
  actividad_id = centro_deportivo.buscar_actividades.find { |a| a.nombre == actividad }.id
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

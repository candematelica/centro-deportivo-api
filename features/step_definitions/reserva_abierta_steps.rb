Dado('que existe la actividad {string} de {int} participantes') do |nombre_actividad, participantes|
  post '/actividades', { nombre: nombre_actividad, participantes:, precio: 1000 }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
  @actividad_id = JSON.parse(last_response.body, symbolize_names: true)[:id]
  post '/canchas', { id_actividad: @actividad_id }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
end

Y('que existe otro usuario registrado {string}') do |nombre_usuario|
  post '/usuarios', {
    username: nombre_usuario,
    nombre: nombre_usuario,
    email: "#{nombre_usuario}@test.com"
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }

  expect(last_response.status).to eq(201)
end

Dado('que no existen turnos reservados') do
  # por defecto no hay reservas
end

Cuando('creo una reserva abierta para {string} el {string} a las {string}') do |_actividad, fecha, horario|
  @fecha = fecha
  @horario = horario
  # @tipo_reserva = 'abierta'
  post '/reservas', { actividad_id: @actividad_id,
                      fecha:,
                      horario:,
                      usuario_id: @usuario_id,
                      tipo_reserva: 'abierta' }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('se crea la reserva abierta exitosamente') do
  expect(last_response.status).to eq(201)
  reserva = JSON.parse(last_response.body, symbolize_names: true)
  @reserva_id = reserva[:id]
  expect(reserva).to have_key(:id)
  expect(reserva[:actividad_id]).to eq(@actividad_id)
  expect(reserva[:usuario_id]).to eq(@usuario_id)
  expect(reserva[:fecha]).to eq(@fecha.to_s)
  expect(reserva[:horario]).to eq(@horario)
  expect(reserva[:tipo]).to eq('abierta')
end

Entonces('puedo ver la reserva abierta para {string} el {string} a las {string} en mis reservas') do |_actividad, _fecha, _horario|
  get "/usuarios/#{@usuario_id}/reservas"
  expect(last_response.status).to eq(200)
  reservas = JSON.parse(last_response.body, symbolize_names: true)
  reserva_encontrada = reservas.find do |reserva|
    reserva[:actividad_id] == @actividad_id &&
      reserva[:id] == @reserva_id
  end
  expect(reserva_encontrada).to_not be_nil
end

Dado('que el usuario {string} creó una reserva abierta para {string} el {string} a las {string}') do |username, actividad, fecha, horario|
  get "/usuarios/por-username/#{username}"
  usuario = JSON.parse(last_response.body, symbolize_names: true)
  @usuario_id = usuario[:id]
  # está fulero pero necesitamos avanzar
  get '/actividades'
  actividad_obj = JSON.parse(last_response.body, symbolize_names: true)
                      .find { |act| act[:nombre] == actividad }
  @actividad_id = actividad_obj[:id]

  post '/reservas', { actividad_id: @actividad_id,
                      fecha: Date.strptime(fecha, '%d-%m-%Y'),
                      horario:,
                      usuario_id: @usuario_id,
                      tipo_reserva: 'abierta' }.to_json, { 'CONTENT_TYPE' => 'application/json' }

  @reserva_id = JSON.parse(last_response.body, symbolize_names: true)[:id]
  puts "Reserva abierta creada con ID: #{@reserva_id}"
end

Cuando('busco las reservas abiertas para {string}') do |_nombre_actividad|
  get "/actividades/#{@actividad_id}/reservas-abiertas"
end

Entonces('veo una reserva abierta para {string} el {string} a las {string} con {int} participante faltante') do |_actividad, fecha, horario, _participantes|
  reservas = JSON.parse(last_response.body, symbolize_names: true)
  expect(reservas).to include(a_hash_including(fecha: Date.strptime(fecha, '%d-%m-%Y').strftime('%Y-%m-%d'), horario:))
end

Cuando('me uno a la reserva abierta para {string} el {string} a las {string}') do |_actividad, _fecha, _hora|
  post "/reservas/#{@reserva_id}/abiertas", { usuario_id: @usuario_id }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(200)
end

Entonces('veo una reserva abierta para {string} el {string} a las {string} con {int} participantes faltante') do |_actividad, fecha, horario, _participantes|
  reservas = JSON.parse(last_response.body, symbolize_names: true)
  expect(reservas).to include(a_hash_including(fecha: Date.strptime(fecha, '%d-%m-%Y').strftime('%Y-%m-%d'), horario:))
end

Entonces('puedo ver la reserva abierta para {string} el {string} a las {string} en mis reservas con estado {string}') do |_actividad, fecha, horario, _estado|
  expect(last_response.status).to eq(200)
  get "/usuarios/#{@usuario_id}/reservas"
  expect(last_response.status).to eq(200)
  reservas = JSON.parse(last_response.body, symbolize_names: true)
  expect(reservas).to include(a_hash_including(fecha: Date.strptime(fecha, '%d-%m-%Y').strftime('%Y-%m-%d'), horario:))
end

Entonces('no veo reservas abiertas') do
  reservas = JSON.parse(last_response.body, symbolize_names: true)
  expect(reservas).to be_empty
end

Cuando('el usuario {string} hace una reserva para {string} el {string} a las {string}') do |username, actividad, fecha, hora|
  get "/usuarios/por-username/#{username}"
  usuario = JSON.parse(last_response.body, symbolize_names: true)
  usuario_id = usuario[:id]
  get '/actividades'
  actividades = JSON.parse(last_response.body, symbolize_names: true)
  actividad_obj = actividades.find { |act| act[:nombre] == actividad }
  actividad_id = actividad_obj[:id]
  post '/reservas', { actividad_id:,
                      fecha:,
                      horario: hora,
                      usuario_id:,
                      tipo_reserva: 'abierta' }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
end

Entonces('la reserva abierta para {string} el {string} a las {string} tiene estado {string}') do |actividad, fecha, hora, estado|
  get "/usuarios/#{@usuario_id}/reservas"
  expect(last_response.status).to eq(200)
  reservas = JSON.parse(last_response.body, symbolize_names: true)
  reserva_encontrada = reservas.find do |reserva|
    reserva[:actividad][:nombre] == actividad &&
      reserva[:fecha] == fecha &&
      reserva[:horario] == hora &&
      reserva[:estado] == estado
  end
  expect(reserva_encontrada).to_not be_nil
end

Cuando('veo mis reservas') do
  get "/usuarios/#{@usuario_id}/reservas"
end

Entonces('veo una reserva abierta para {string} el {string} a las {string} con con estado {string}') do |_actividad, fecha, hora, estado|
  get "/usuarios/#{@usuario_id}/reservas"
  expect(last_response.status).to eq(200)
  reservas = JSON.parse(last_response.body, symbolize_names: true)
  puts reservas
  expect(reservas).to include(a_hash_including(fecha: Date.strptime(fecha, '%d-%m-%Y').strftime('%Y-%m-%d'), horario: hora, estado:))
end

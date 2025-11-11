Cuando('cancelo mi reserva de {string} el día {string} a las {string}') do |actividad, fecha, horario|
  get "/usuarios/#{@usuario_id}/reservas"
  reservas = JSON.parse(last_response.body, symbolize_names: true)
  reserva_a_cancelar = reservas.find do |r|
    r[:actividad][:nombre] == actividad &&
      r[:fecha] == Date.strptime(fecha, '%d-%m-%Y').to_s &&
      r[:horario] == horario
  end

  expect(reserva_a_cancelar).not_to be_nil
  patch "/reservas/#{reserva_a_cancelar[:id]}", {
    estado: 'Cancelada'
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('se cancela exitosamente') do
  expect(last_response.status).to eq(200)
end

Dado('he realizado la reserva para {string} el día {string} a las {string} y la he cancelado') do |actividad, fecha, horario|
  actividades = get '/actividades'
  expect(actividades.status).to eq(200)
  actividad_id = JSON.parse(actividades.body, symbolize_names: true).find { |a| a[:nombre] == actividad }[:id]

  post '/reservas', {
    actividad_id:,
    fecha: Date.strptime(fecha, '%d-%m-%Y').to_s,
    horario:,
    usuario_id: @usuario_id
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }

  expect(last_response.status).to eq(201)

  reserva_creada = JSON.parse(last_response.body, symbolize_names: true)
  reserva_id = reserva_creada[:id]
  patch "/reservas/#{reserva_id}", {
    estado: 'Cancelada'
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(200)
end

Cuando('realizo la reserva para {string} el día {string} a las {string}') do |actividad, fecha, horario|
  actividades = get '/actividades'
  expect(actividades.status).to eq(200)
  @actividad_id = JSON.parse(actividades.body, symbolize_names: true).find { |a| a[:nombre] == actividad }[:id]
  @fecha = Date.strptime(fecha, '%d-%m-%Y').to_s
  @horario = horario

  post '/reservas', {
    actividad_id: @actividad_id,
    fecha: @fecha,
    horario: @horario,
    usuario_id: @usuario_id
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
end

Entonces('veo la reserva para {string} el día {string} a las {string} con estado {string}') do |actividad, fecha, horario, estado|
  get "/usuarios/#{@usuario_id}/reservas"
  expect(last_response.status).to eq(200)
  reservas = JSON.parse(last_response.body, symbolize_names: true)
  reserva_encontrada = reservas.find do |r|
    r[:actividad][:nombre] == actividad &&
      r[:fecha] == Date.strptime(fecha, '%d-%m-%Y').to_s &&
      r[:horario] == horario &&
      r[:estado] == estado
  end
  expect(reserva_encontrada).not_to be_nil
end

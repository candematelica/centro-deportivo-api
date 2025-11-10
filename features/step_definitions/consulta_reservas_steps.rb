Dado('no he realizado reservas') do
  # nada
end

Cuando('consulto mi historial de reservas') do
  get "/usuarios/#{@usuario_id}/reservas"
  expect(last_response.status).to eq(200)
  @reservas = JSON.parse(last_response.body, symbolize_names: true)
end

Entonces('no obtengo reservas') do
  expect(@reservas).to be_empty
end

Dado('he realizado la reserva para {string} el día {string} a las {string}') do |actividad, fecha, horario|
  @horario = horario
  @fecha = Date.strptime(fecha, '%d-%m-%Y')
  @usuario_id = centro_deportivo.usuarios.find { |u| u.username == username }.id
  @actividad_id = centro_deportivo.buscar_actividades.find { |a| a.nombre == actividad }.id
  post '/reservas', { actividad_id: @actividad_id,
                      fecha: @fecha,
                      horario: @horario,
                      usuario_id: @usuario_id }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('veo la reserva para {string} el día {string} a las {string}') do |_actividad, fecha, horario|
  expect(@reservas).not_to be_empty
  reserva_encontrada = @reservas.any? do |reserva|
    reserva[:actividad_id] == @actividad_id &&
      reserva[:fecha] == Date.strptime(fecha, '%d-%m-%Y').to_s &&
      reserva[:horario] == horario
  end
  expect(reserva_encontrada).to be true
end

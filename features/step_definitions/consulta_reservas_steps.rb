centro_deportivo = app.settings.centro_deportivo

Dado('no he realizado reservas') do
  # nada
end

Cuando('consulto mi historial de reservas') do
  get "/usuarios/#{@usuario_id}/reservas"
end

Entonces('no obtengo reservas') do
  reservas = JSON.parse(last_response.body, symbolize_names: true)
  expect(reservas).to be_empty
end

Dado('he realizado la reserva para {string} el día {string} a las {string}') do |actividad, fecha, horario|
  @horario = horario
  @fecha = Date.strptime(fecha, '%d-%m-%Y').to_s
  @usuario_id = centro_deportivo.usuarios.find { |u| u.username == @nombre_usuario }.id
  actividad_id = centro_deportivo.buscar_actividades.find { |a| a.nombre == actividad }.id
  post '/reservas', { actividad_id:,
                      fecha: @fecha,
                      horario: @horario,
                      usuario_id: @usuario_id,
                      tipo_reserva: 'cerrada' }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('veo la reserva para {string} el día {string} a las {string}') do |nombre, fecha, horario|
  expect(last_response.status).to eq(200)
  reservas = JSON.parse(last_response.body, symbolize_names: true)

  # Convertir la fecha del parámetro al mismo formato que se usó al crear la reserva
  fecha_iso = Date.strptime(fecha, '%d-%m-%Y').to_s

  reserva_encontrada = reservas.find do |reserva|
    reserva[:fecha] == fecha_iso &&
      reserva[:horario] == horario &&
      reserva[:actividad][:nombre] == nombre
  end

  expect(reserva_encontrada).not_to be_nil
end

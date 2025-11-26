Dado('no he realizado reservas') do
  # nada
end

Cuando('consulto mi historial de reservas') do
  @response = faraday.get("usuarios/#{@usuario_id}/reservas")
  expect(@response.status).to eq 200
end

Entonces('no obtengo reservas') do
  reservas = JSON.parse(@response.body, symbolize_names: true)
  expect(reservas).to be_empty
end

Dado('he realizado la reserva para {string} el día {string} a las {string}') do |actividad, fecha, horario|
  @horario = horario
  @fecha = Date.strptime(fecha, '%d-%m-%Y').to_s
  crear_reserva_para_usuario(@usuario_id, actividad, fecha, horario)
  expect(@response.status).to eq 201
end

Entonces('veo la reserva para {string} el día {string} a las {string}') do |nombre, fecha, horario|
  reservas = JSON.parse(@response.body, symbolize_names: true)

  # Convertir la fecha del parámetro al mismo formato que se usó al crear la reserva
  fecha_iso = Date.strptime(fecha, '%d-%m-%Y').to_s

  reserva_encontrada = reservas.find do |reserva|
    reserva[:fecha] == fecha_iso &&
      reserva[:horario] == horario &&
      reserva[:actividad][:nombre] == nombre
  end

  expect(reserva_encontrada).not_to be_nil
end

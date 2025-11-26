Cuando('cancelo mi reserva de {string} el día {string} a las {string}') do |actividad, fecha, horario|
  response = faraday.get("usuarios/#{@usuario_id}/reservas")
  reservas = JSON.parse(response.body, symbolize_names: true)
  reserva_a_cancelar = reservas.find do |r|
    r[:actividad][:nombre] == actividad &&
      r[:fecha] == Date.strptime(fecha, '%d-%m-%Y').to_s &&
      r[:horario] == horario
  end

  expect(reserva_a_cancelar).not_to be_nil
  @response = faraday.put("reservas/#{reserva_a_cancelar[:id]}/estado/cancelada")
end

Entonces('se cancela exitosamente') do
  expect(@response.status).to eq(200)
end

Dado('he realizado la reserva para {string} el día {string} a las {string} y la he cancelado') do |actividad, fecha, horario|
  actividad_id = buscar_actividad_por_nombre(actividad)[:id]

  response = faraday.post('reservas', {
    actividad_id:,
    fecha: Date.strptime(fecha, '%d-%m-%Y').to_s,
    horario:,
    usuario_id: @usuario_id,
    tipo_reserva: 'cerrada'
  }.to_json, { 'CONTENT_TYPE' => 'application/json' })

  expect(response.status).to eq(201)

  reserva_creada = JSON.parse(response.body, symbolize_names: true)
  reserva_id = reserva_creada[:id]
  response = faraday.put("reservas/#{reserva_id}/estado/cancelada")
  expect(response.status).to eq(200)
end

Cuando('realizo la reserva para {string} el día {string} a las {string}') do |actividad, fecha, horario|
  actividades = faraday.get('actividades')
  expect(actividades.status).to eq(200)
  @actividad_id = JSON.parse(actividades.body, symbolize_names: true).find { |a| a[:nombre] == actividad }[:id]
  @fecha = Date.strptime(fecha, '%d-%m-%Y').to_s
  @horario = horario

  @response = faraday.post('reservas', {
    actividad_id: @actividad_id,
    fecha: @fecha,
    horario: @horario,
    usuario_id: @usuario_id,
    tipo_reserva: 'cerrada'
  }.to_json, { 'CONTENT_TYPE' => 'application/json' })
  expect(@response.status).to eq(201)
end

Entonces('veo la reserva para {string} el día {string} a las {string} con estado {string}') do |actividad, fecha, horario, estado|
  response = faraday.get("usuarios/#{@usuario_id}/reservas")
  expect(response.status).to eq(200)
  reservas = JSON.parse(response.body, symbolize_names: true)
  reserva_encontrada = reservas.find do |r|
    r[:actividad][:nombre] == actividad &&
      r[:fecha] == Date.strptime(fecha, '%d-%m-%Y').to_s &&
      r[:horario] == horario &&
      r[:estado] == estado
  end
  expect(reserva_encontrada).not_to be_nil
end

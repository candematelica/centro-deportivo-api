MENSAJE_ERROR_RESERVA_LLUVIA = 'Las condiciones climáticas no son aptas para realizar la reserva.'.freeze

Dado('que se pronostica lluvia para el {string} a las {string}') do |dia, hora|
  response = faraday.post('/test/proveedores/pronostico-clima', {
    fecha: formatear_fecha_visible_a_iso(dia),
    horario: hora,
    apto: false
  }.to_json, { 'CONTENT_TYPE' => 'application/json' })
  expect(response.status).to eq(201)
end

Cuando('hago una reserva para {string} el {string} a las {string}') do |actividad, dia, hora|
  crear_reserva_para_usuario(@usuario_id, actividad, dia, hora)
end

Entonces('no se realiza la reserva por mal clima') do
  expect(@response.status).to eq(400)
  respuesta = JSON.parse(@response.body, symbolize_names: true)
  expect(respuesta[:error]).to eq(MENSAJE_ERROR_RESERVA_LLUVIA)
end

Dado('que no se pronostica lluvia para el {string} a las {string}') do |dia, hora|
  response = faraday.post('/test/proveedores/pronostico-clima', {
    fecha: formatear_fecha_visible_a_iso(dia),
    horario: hora,
    apto: true
  }.to_json, { 'CONTENT_TYPE' => 'application/json' })
  expect(response.status).to eq(201)
end

Entonces('se realiza la reserva') do
  expect(@response.status).to eq(201)
end

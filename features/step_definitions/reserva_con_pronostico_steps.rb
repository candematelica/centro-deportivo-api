MENSAJE_ERROR_RESERVA_LLUVIA = 'No se puede realizar la reserva debido a pronóstico de lluvia.'.freeze

Dado('que se pronostica lluvia para el {string} a las {string}') do |dia, hora|
  settings = app.settings
  fecha = Date.strptime(dia, '%d-%m-%Y')
  horario = hora
  settings.provider_pronostico.agregar_pronostico_lluvia(fecha, horario)
end

Cuando('hago una reserva para {string} el {string} a las {string}') do |actividad, dia, hora|
  crear_reserva_para_usuario(@usuario_id, actividad, dia, hora)
end

Entonces('no se realiza la reserva por mal clima') do
  expect(last_response.status).to eq(400)
  respuesta = JSON.parse(last_response.body, symbolize_names: true)
  expect(respuesta[:error]).to eq(MENSAJE_ERROR_RESERVA_LLUVIA)
end

Dado('que no se pronostica lluvia para el {string} a las {string}') do |dia, hora|
  settings = app.settings
  fecha = Date.strptime(dia, '%d-%m-%Y')
  horario = hora
  settings.provider_pronostico.agregar_pronostico_sin_lluvia(fecha, horario)
end

Entonces('se realiza la reserva') do
  expect(last_response.status).to eq(201)
end

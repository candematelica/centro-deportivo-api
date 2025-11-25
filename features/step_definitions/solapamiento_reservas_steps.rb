MENSAJE_ERROR = "Ya tienes una reserva para el turno seleccionado.".freeze

Dado('que el usuario {string} hizo reserva abierta para {string} el {string} a las {string}') do |username, actividad, dia, horario|
  usuario = obtener_usuario_por_username(username)
  actividad = buscar_actividad_por_nombre(actividad)
  @actividad_id = actividad.id
  @fecha = formatear_fecha_visible_a_iso(dia)
  crear_reserva_abierta_para_usuario(usuario[:id], actividad[:id], dia, horario)
end

Dado('me uní a la reserva abierta para {string} el {string} a las {string}') do |actividad, dia, horario|
    reserva = buscar_reserva('abierta', @actividad_id, dia, horario)
    expect(reserva).not_to be_nil
    
    unirse_a_reserva_abierta(@usuario_id, @actividad_id, dia, horario)
end

Cuando('me quiero unir nuevamente a la reserva abierta para {string} el {string} a las {string}') do |actividad, dia, horario|
    reserva = buscar_reserva('abierta', @actividad_id, dia, horario)
    expect(reserva).not_to be_nil
    
    unirse_a_reserva_abierta(@usuario_id, @actividad_id, dia, horario)
end

Entonces('no puedo unirme a la reserva debido a que ya cuento con una reserva en ese horario') do
    expect(last_response.status).to eq(400)
    error_response = JSON.parse(last_response.body, symbolize_names: true)
    expect(error_response[:error]).to eq(MENSAJE_ERROR)
end

Dado('que hice una reserva recurrente para la actividad {string} los {string} a las {string}') do |actividad, dia, horario|
    crear_reserva_recurrente_para_usuario(@usuario_id, actividad, dia, horario)
end

Cuando('quiero hacer una reserva recurrente para la actividad {string} los {string} a las {string}') do |actividad, dia, horario|
    crear_reserva_recurrente_para_usuario(@usuario_id, actividad, dia, horario)
end

Entonces('no se realiza la reserva debido a que ya cuento con una reserva en ese horario') do
    expect(last_response.status).to eq(400)
    error_response = JSON.parse(last_response.body, symbolize_names: true)
    expect(error_response[:error]).to eq(MENSAJE_ERROR)
end

Dado('que hice una reserva para {string} los {string} a las {string}') do |actividad, dia, horario|
  crear_reserva_para_usuario(@usuario_id, actividad, dia, horario)
end

Cuando('quiero hacer una reserva para {string} los {string} a las {string}') do |actividad, dia, horario|
  crear_reserva_para_usuario(@usuario_id, actividad, dia, horario)
end
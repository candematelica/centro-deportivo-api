Dado('que el día {string} realicé una reserva recurrente para {string} los días {string} a las {string}') do |fecha, nombre_actividad, dia, horario|
  parsed_date = Date.strptime(fecha, '%d-%m-%Y')
  app.settings.proveedor_fecha.today = parsed_date
  crear_reserva_recurrente_para_usuario(@usuario_id, nombre_actividad, dia, horario)
end

Cuando('cancelo mi reserva recurrente para {string} los días {string} a las {string}') do |nombre_actividad, dia, horario|
  @response = faraday.get("usuarios/#{@usuario_id}/reservas-recurrentes")
  reservas = JSON.parse(@response.body, symbolize_names: true)
  reserva_a_cancelar = reservas.find do |r|
    r[:actividad][:nombre] == nombre_actividad &&
      r[:dia_semana] == dia &&
      r[:horario] == horario
  end

  expect(reserva_a_cancelar).not_to be_nil
  put "/reservas-recurrentes/#{reserva_a_cancelar[:id]}/estado/cancelada"
end

Cuando('realizo una reserva única para {string} para el día {string} a las {string}') do |nombre_actividad, fecha, horario|
  crear_reserva_para_usuario(@usuario_id, nombre_actividad, fecha, horario)
end

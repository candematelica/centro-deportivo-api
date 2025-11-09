Dado('que existe un usuario registrado {string}') do |nombre_usuario|
  post '/usuarios', {
    username: nombre_usuario,
    nombre: nombre_usuario,
    email: "#{nombre_usuario}@test.com"
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }

  expect(last_response.status).to eq(201)
end

Dado('hoy es {string} y son las {string}') do |_dia, _hora|
  pending # Write code here that turns the phrase above into concrete actions
end

Dado('que existe la actividad {string} con {int} canchas') do |nombre_actividad, cantidad_canchas|
  post '/actividades', { nombre: nombre_actividad, participantes: 2, precio: 100 }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)

  (1..cantidad_canchas).each do |_i|
    actividad_id = JSON.parse(last_response.body, symbolize_names: true)[:id]
    post '/canchas', { id_actividad: actividad_id }.to_json, { 'CONTENT_TYPE' => 'application/json' }
    expect(last_response.status).to eq(201)
  end
end

Cuando('el usuario {string} hace una reserva para {string} a las {string}') do |_string, _string2, _string3|
  pending # Write code here that turns the phrase above into concrete actions
end

Entonces('se reserva exitosamente') do
  pending # Write code here that turns the phrase above into concrete actions
end

Entonces('no se realiza la reserva') do
  pending # Write code here that turns the phrase above into concrete actions
end

Dado('que existe la actividad {string} con 1 cancha') do |nombre_actividad|
  post '/actividades', { nombre: nombre_actividad, participantes: 2, precio: 100 }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)

  actividad_id = JSON.parse(last_response.body, symbolize_names: true)[:id]
  post '/canchas', { id_actividad: actividad_id }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
end

Cuando('el usuario {string} hace una reserva para {string} a las {string} de la actividad {string}') do |_string, _string2, _string3, _string4|
  pending # Write code here that turns the phrase above into concrete actions
end

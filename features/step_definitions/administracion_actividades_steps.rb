Dado('que ingreso el nombre {string}, participantes {int}, precio {float}') do |nombre, participantes, precio|
  @nombre = nombre
  @participantes = participantes
  @precio = precio
end

Cuando('creo la actividad') do
  post '/actividades', { nombre: @nombre, participantes: @participantes, precio: @precio }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  @respuesta = last_response
  @respuesta_json = JSON.parse(@respuesta.body, symbolize_names: true) if @respuesta.body
end

Entonces('la actividad se registra exitosamente') do
  expect(@respuesta.status).to eq(201)
  expect(@respuesta_json).to have_key(:id)
  expect(@respuesta_json[:nombre]).to eq(@nombre)
  expect(@respuesta_json[:participantes]).to eq(@participantes)
  expect(@respuesta_json[:precio]).to eq(@precio)
end

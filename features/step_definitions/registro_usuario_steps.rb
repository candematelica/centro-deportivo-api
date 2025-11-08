# language: es
Dado('que mi nombre de usuario es {string}') do |nombre_usuario|
  @nombre_usuario = nombre_usuario
end

Dado('que inicio el proceso de registro') do
end

Cuando('completo el proceso con el nombre {string} e email {string}') do |nombre, email|
  @datos_registro = {
    username: @nombre_usuario,
    nombre: nombre,
    email: email
  }

  post '/usuarios', @datos_registro.to_json, { 'CONTENT_TYPE' => 'application/json' }

  @respuesta = last_response
  @respuesta_json = JSON.parse(@respuesta.body, symbolize_names: true) if @respuesta.body
end

Entonces('mi usuario se registra exitosamente') do
  expect(@respuesta.status).to eq(201)
  expect(@respuesta_json).to have_key(:id)
  expect(@respuesta_json[:email]).to eq(@datos_registro[:email])
  expect(@respuesta_json[:username]).to eq(@datos_registro[:username])
  expect(@respuesta_json[:nombre]).to eq(@datos_registro[:nombre])
end
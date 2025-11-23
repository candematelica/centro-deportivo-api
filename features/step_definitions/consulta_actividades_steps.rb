Dado('que soy un usuario registrado') do
  @nombre_usuario = 'usuario_test'
  post '/usuarios', {
    username: @nombre_usuario,
    nombre: @nombre_usuario,
    email: "#{@nombre_usuario}@test.com"
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
  @usuario = JSON.parse(last_response.body, symbolize_names: true)
  @usuario_id = @usuario[:id]
end

Dado('que se ofrece la actividad {string} de {int} participantes y precio {float}') do |actividad, participantes, precio|
  post '/actividades', { nombre: actividad, participantes:, precio: }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)
end

Cuando('consulto las actividades ofrecidas') do
  get '/actividades'
end

Entonces('se muestra la actividad {string} de {int} participantes y precio {float}') do |string, int, float|
  expect(last_response.status).to eq(200)
  actividades = JSON.parse(last_response.body, symbolize_names: true)
  expect(actividades).to include(a_hash_including(nombre: string, participantes: int, precio: float))
end

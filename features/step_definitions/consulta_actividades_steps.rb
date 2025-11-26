Dado('que soy un usuario registrado') do
  @nombre_usuario = 'usuario_test'
  @usuario = obtener_usuario_por_username('usuario_test')

  if @usuario.nil?
    response = faraday.post '/usuarios', {
      username: 'usuario_test',
      nombre: 'usuario_test',
      email: 'usuario_test@test.com',
      telegram_chat_id: '123456789'
    }.to_json, { 'CONTENT_TYPE' => 'application/json' }
    expect(response.status).to eq(201)

    @usuario = JSON.parse(response.body, symbolize_names: true)
  end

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

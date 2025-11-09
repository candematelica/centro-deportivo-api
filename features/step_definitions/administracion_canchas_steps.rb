Dado('que existe la actividad {string}') do |nombre|
  @actividad_nombre = nombre
  repo_usuarios = RepositorioUsuarios.new
  repo_actividades = RepositorioActividades.new
  repo_canchas = RepositorioCanchas.new
  @sistema = Sistema.new(repo_usuarios, repo_actividades, repo_canchas, ProveedorFecha.new)
  @sistema.crear_actividad(@actividad_nombre, 10, 100.0)
end

Cuando('registro una cancha para actividad {string}') do |nombre_actividad|
  @id_actividad = @sistema.buscar_actividades.find { |a| a.nombre == nombre_actividad }&.id
  post '/canchas', { id_actividad: @id_actividad }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  @respuesta = last_response
  @respuesta_json = JSON.parse(@respuesta.body, symbolize_names: true) if @respuesta.body
end

Entonces('la cancha se registra exitosamente') do
  expect(@respuesta.status).to eq(201)
  expect(@respuesta_json).to have_key(:id)
  expect(@respuesta_json[:id_actividad]).to eq(@id_actividad)
end

Dado('que no existen actividades registradas') do
  repo_usuarios = RepositorioUsuarios.new
  repo_actividades = RepositorioActividades.new
  repo_canchas = RepositorioCanchas.new
  @sistema = Sistema.new(repo_usuarios, repo_actividades, repo_canchas, ProveedorFecha.new)
end

Entonces('la cancha no se registra') do
  puts "Respuesta status: #{@respuesta.status}, body: #{@respuesta.body}"
  puts "@id_actividad: #{@id_actividad.inspect}"
  expect(@respuesta.status).to eq(400)
  expect(@respuesta_json).to have_key(:error)
end

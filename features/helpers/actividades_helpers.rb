def crear_actividad_con_canchas(nombre:, participantes: 2, precio: 1000, cantidad_canchas: 1) # rubocop:disable Metrics/AbcSize
  response = faraday.post('/actividades', {
    nombre:,
    participantes:,
    precio:
  }.to_json, { 'CONTENT_TYPE' => 'application/json' })
  expect(response.status).to eq(201)
  actividad = JSON.parse(response.body, symbolize_names: true)

  cantidad_canchas.times do
    response = faraday.post('/canchas', { id_actividad: actividad[:id] }.to_json, { 'CONTENT_TYPE' => 'application/json' })
    expect(response.status).to eq(201)
  end

  actividad
end

def buscar_actividad_por_nombre(nombre)
  @response = faraday.get('/actividades')
  expect(@response.status).to eq(200)
  actividades = JSON.parse(@response.body, symbolize_names: true)
  actividades.find { |actividad| actividad[:nombre] == nombre }
end

# Helpers para crear de forma consistente actividades usadas en tests,
# evitando eliminarlas en tests de aceptación (asimilar como seeds).
def valores_defecto_actividades(nombre)
  case nombre
  when 'Tenis'
    { participantes: 2, precio: 1000.0, canchas: 1 }
  when 'Futbol 5'
    { participantes: 10, precio: 5000.0, canchas: 2 }
  else
    raise "No hay valores por defecto para la actividad #{nombre}"
  end
end

def obtener_o_crear_actividad_por_nombre(nombre, cantidad_canchas)
  actividad = buscar_actividad_por_nombre(nombre)
  return actividad unless actividad.nil?

  expect(cantidad_canchas).to eq(valores_defecto_actividades(nombre)[:canchas])

  valores_defecto = valores_defecto_actividades(nombre)
  crear_actividad_con_canchas(
    nombre:,
    participantes: valores_defecto[:participantes],
    precio: valores_defecto[:precio],
    cantidad_canchas: valores_defecto[:canchas]
  )
end

def crear_actividad_con_canchas(nombre:, participantes: 2, precio: 1000, cantidad_canchas: 1)
  actividad = app.settings.centro_deportivo.crear_actividad(nombre, participantes, precio)

  cantidad_canchas.times do
    app.settings.centro_deportivo.crear_cancha(actividad.id)
  end

  actividad
end

def buscar_actividad_por_nombre(nombre)
  actividades = app.settings.centro_deportivo.buscar_actividades
  actividades.find { |actividad| actividad.nombre == nombre }
end

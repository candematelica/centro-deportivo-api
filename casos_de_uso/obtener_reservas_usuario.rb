class ObtenerReservasUsuario
  def initialize(repositorio_reservas, repositorio_usuarios, repositorio_participaciones, repositorio_actividades, centro_deportivo)
    @repositorio_reservas = repositorio_reservas
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_participaciones = repositorio_participaciones
    @repositorio_actividades = repositorio_actividades
    @centro_deportivo = centro_deportivo
  end

  def ejecutar(usuario_id)
    puts "Obteniendo reservas para el usuario con ID: #{usuario_id}"
    buscar_reservas_realizadas(usuario_id) + buscar_reservas_participadas(usuario_id)
  end

  private

  def buscar_reservas_realizadas(usuario_id)
    reservas_usuario = @repositorio_reservas.find_by_usuario(usuario_id)
    actividades_ids = reservas_usuario.map(&:actividad_id).uniq
    actividades = actividades_ids.map { |id| @repositorio_actividades.find(id) }
    reservas_usuario_actividades = []
    reservas_usuario.each do |reserva|
      actividad = actividades.find { |a| a.id == reserva.actividad_id }
      reserva.actividad = actividad
      reservas_usuario_actividades << reserva
    end

    @centro_deportivo.actualizar_estado_asistencia_reservas(reservas_usuario_actividades)
    reservas_usuario_actividades
  end

  def buscar_reservas_participadas(usuario_id)
    participaciones = @repositorio_participaciones.find_by_usuario(usuario_id)
    reservas_participadas = obtener_reservas_de_participaciones(participaciones)
    asociar_actividades_a_reservas(reservas_participadas)
  end

  def obtener_reservas_de_participaciones(participaciones)
    participaciones.map { |p| @repositorio_reservas.find(p.reserva.id) }
  end

  def asociar_actividades_a_reservas(reservas)
    actividades = cargar_actividades(reservas)
    reservas_con_actividades = asignar_actividades(reservas, actividades)
    @centro_deportivo.actualizar_estado_asistencia_reservas(reservas_con_actividades)
    reservas_con_actividades
  end

  def cargar_actividades(reservas)
    actividades_ids = reservas.map(&:actividad_id).uniq
    actividades_ids.map { |id| @repositorio_actividades.find(id) }
  end

  def asignar_actividades(reservas, actividades)
    reservas.each do |reserva|
      actividad = actividades.find { |a| a.id == reserva.actividad_id }
      reserva.actividad = actividad
    end
  end
end

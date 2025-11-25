class CrearReservaRecurrente
  def initialize(
    proveedor_fecha,
    repositorio_reservas_recurrentes,
    repositorio_actividades,
    repositorio_usuarios,
    servicio_buscador_canchas_disponibles
  )
    @proveedor_fecha = proveedor_fecha
    @repositorio_reservas_recurrentes = repositorio_reservas_recurrentes
    @repositorio_actividades = repositorio_actividades
    @repositorio_usuarios = repositorio_usuarios
    @servicio_buscador_canchas_disponibles = servicio_buscador_canchas_disponibles
  end

  def ejecutar(usuario_id, actividad_id, dia_semana, horario)
    usuario = @repositorio_usuarios.find(usuario_id)
    usuario.resetear_penalizacion_si_expiro(@proveedor_fecha.obtener_fecha_actual)
    actividad = @repositorio_actividades.find(actividad_id)

    turno = TurnoRecurrente.new(horario, dia_semana)

    verificar_solapamiento(usuario.id, turno)

    cancha_asignada = @servicio_buscador_canchas_disponibles.obtener_cancha_recurrente_a_asignar(
      actividad,
      turno
    )
    raise HorarioNoDisponibleError if cancha_asignada.nil?

    reserva_recurrente = ReservaRecurrente.new(
      usuario:,
      actividad:,
      dia_semana:,
      horario:,
      cancha_id: cancha_asignada.id
    )

    @repositorio_reservas_recurrentes.save(reserva_recurrente)

    reserva_recurrente
  end

  def verificar_solapamiento(usuario_id, turno)
    reservas_recurrentes = @repositorio_reservas_recurrentes.find_by_usuario(usuario_id)
    reservas_recurrentes.each do |reserva|
      raise ReservaSolapadaError if reserva.se_solapa_con?(usuario_id, turno)
    end
  end
end

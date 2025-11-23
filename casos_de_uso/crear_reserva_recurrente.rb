class CrearReservaRecurrente
  def initialize( # rubocop:disable Metrics/ParameterLists
    proveedor_fecha,
    repositorio_reservas_recurrentes,
    repositorio_actividades,
    repositorio_usuarios,
    repositorio_canchas,
    repositorio_reservas
  )
    @proveedor_fecha = proveedor_fecha
    @repositorio_reservas_recurrentes = repositorio_reservas_recurrentes
    @repositorio_actividades = repositorio_actividades
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_canchas = repositorio_canchas
    @repositorio_reservas = repositorio_reservas
  end

  def ejecutar(usuario_id, actividad_id, dia_semana, horario)
    usuario = @repositorio_usuarios.find(usuario_id)
    usuario.resetear_penalizacion_si_expiro(@proveedor_fecha.obtener_fecha_actual)
    actividad = @repositorio_actividades.find(actividad_id)

    buscador_canchas = BuscadorCanchasRecurrentesDisponibles.new(
      @repositorio_canchas,
      @repositorio_reservas,
      @repositorio_reservas_recurrentes,
      dia_semana,
      actividad
    )
    canchas_disponibles = buscador_canchas.buscar_vacias(horario)
    canchas_disponibles = buscador_canchas.buscar_incompletas(horario) if canchas_disponibles.empty?

    raise HorarioNoDisponibleError if canchas_disponibles.empty?

    cancha_asignada = canchas_disponibles.first

    reserva_recurrente = ReservaRecurrente.new(
      usuario:,
      actividad:,
      dia_semana:,
      horario:,
      cancha_id: cancha_asignada.id
    )

    @repositorio_reservas_recurrentes.save(reserva_recurrente)

    cancelar_reservas_incompletas_en_cancha(dia_semana, cancha_asignada)

    reserva_recurrente
  end

  private

  # TODO: Extraer a servicio para reutilizar con cancelada también!
  # Quizás mismo servicio de búsqueda transformando a "asignar cancha disponible"
  # que internamente haga la búsqueda + asignación + cancelación de incompletas
  def cancelar_reservas_incompletas_en_cancha(dia_semana, cancha)
    reservas_incompletas = @repositorio_reservas.find_by_dia_y_canchas(dia_semana, [cancha])

    reservas_incompletas.each do |reserva|
      next if reserva.estado != Reserva::ESTADO_INCOMPLETA

      reserva.modificar_estado(Reserva::ESTADO_CANCELADA)
      @repositorio_reservas.save(reserva)
    end
  end
end

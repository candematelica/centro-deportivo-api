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
    actividad = @repositorio_actividades.find(actividad_id)

    buscador_canchas = BuscadorCanchasRecurrentesDisponibles.new(
      @repositorio_canchas,
      @repositorio_reservas,
      @repositorio_reservas_recurrentes,
      dia_semana,
      actividad
    )
    canchas_disponibles = buscador_canchas.buscar(horario)
    raise HorarioNoDisponibleError if canchas_disponibles.empty?

    reserva_recurrente = ReservaRecurrente.new(
      usuario:,
      actividad:,
      dia_semana:,
      horario:,
      cancha_id: canchas_disponibles.first.id
    )

    @repositorio_reservas_recurrentes.save(reserva_recurrente)

    reserva_recurrente
  end
end

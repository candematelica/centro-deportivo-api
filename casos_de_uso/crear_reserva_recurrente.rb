class CrearReservaRecurrente
  def initialize(
    proveedor_fecha,
    repositorio_reservas_recurrentes,
    repositorio_actividades,
    repositorio_usuarios,
    repositorio_canchas
  )
    @proveedor_fecha = proveedor_fecha
    @repositorio_reservas_recurrentes = repositorio_reservas_recurrentes
    @repositorio_actividades = repositorio_actividades
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_canchas = repositorio_canchas
  end

  def ejecutar(usuario_id, actividad_id, dia_semana, horario)
    actividad = @repositorio_actividades.find(actividad_id)
    usuario = @repositorio_usuarios.find(usuario_id)

    cancha_disponible = buscar_cancha_disponible(actividad, dia_semana, horario)
    raise HorarioNoDisponibleError if cancha_disponible.nil?

    reserva_recurrente = ReservaRecurrente.new(
      usuario:,
      actividad:,
      dia_semana:,
      horario:,
      cancha_id: cancha_disponible.id
    )

    @repositorio_reservas_recurrentes.save(reserva_recurrente)

    reserva_recurrente
  end

  private

  def buscar_cancha_disponible(actividad, dia_semana, horario)
    canchas = @repositorio_canchas.find_by_actividad(actividad.id)
    reservas_recurrentes = @repositorio_reservas_recurrentes.find_by_dia_semana_y_canchas(dia_semana, canchas)

    canchas.each do |cancha|
      ocupada = reservas_recurrentes.any? do |reserva_recurrente|
        reserva_recurrente.cancha_id == cancha.id && reserva_recurrente.horario == horario
      end

      return cancha unless ocupada
    end

    nil
  end
end

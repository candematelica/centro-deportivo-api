class CrearReservaRecurrente
  def initialize(proveedor_fecha, repositorio_reservas_recurrentes, repositorio_actividades, repositorio_usuarios)
    @proveedor_fecha = proveedor_fecha
    @repositorio_reservas_recurrentes = repositorio_reservas_recurrentes
    @repositorio_actividades = repositorio_actividades
    @repositorio_usuarios = repositorio_usuarios
  end

  def ejecutar(usuario_id, actividad_id, dia_semana, horario)
    actividad = @repositorio_actividades.find(actividad_id)
    usuario = @repositorio_usuarios.find(usuario_id)

    reserva_recurrente = ReservaRecurrente.new(
      usuario:,
      actividad:,
      dia_semana:,
      horario:,
      cancha_id: 1
    )

    @repositorio_reservas_recurrentes.save(reserva_recurrente)

    reserva_recurrente
  end
end

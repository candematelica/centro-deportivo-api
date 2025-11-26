class ValidadorTurnoPuntual
  def initialize(repositorio_reservas_recurrentes, repositorio_participaciones)
    @repositorio_reservas_recurrentes = repositorio_reservas_recurrentes
    @repositorio_participaciones = repositorio_participaciones
  end

  def validar_contra_reservas_recurrentes(usuario_id, turno)
    return unless turno.respond_to?(:fecha)

    dia_turno = dia_de_semana_de_fecha(turno.fecha)
    reservas_recurrentes = @repositorio_reservas_recurrentes.find_by_usuario(usuario_id) || []

    validar_reservas_recurrentes(dia_turno, reservas_recurrentes, turno)
    validar_participaciones_recurrentes(usuario_id, dia_turno, turno)
  end

  private

  def validar_reservas_recurrentes(dia_turno, reservas_recurrentes, turno)
    reservas_recurrentes.each do |reserva_recurrente|
      validar_conflicto_reserva_recurrente(dia_turno, reserva_recurrente, turno)
    end
  end

  def validar_conflicto_reserva_recurrente(dia_turno, reserva_recurrente, turno)
    return unless reserva_recurrente.respond_to?(:dia_semana) && reserva_recurrente.respond_to?(:horario)

    raise ReservaSolapadaError if hay_conflicto?(dia_turno, reserva_recurrente, turno)
  end

  def validar_participaciones_recurrentes(usuario_id, dia_turno, turno)
    participaciones = obtener_participaciones(usuario_id)

    participaciones.each do |participacion|
      validar_participacion_recurrente(participacion, dia_turno, turno)
    end
  end

  def validar_participacion_recurrente(participacion, dia_turno, turno)
    return unless participacion.respond_to?(:reserva)

    reserva = participacion.reserva
    return unless reserva.respond_to?(:dia_semana) && reserva.respond_to?(:horario)

    estado = obtener_estado(reserva)
    raise ReservaSolapadaError if dia_turno == reserva.dia_semana && reserva.horario == turno.horario && estado != Reserva::ESTADO_CANCELADA
  end

  def hay_conflicto?(dia_turno, reserva_recurrente, turno)
    estado = obtener_estado(reserva_recurrente)
    dia_turno == reserva_recurrente.dia_semana &&
      turno.respond_to?(:horario) &&
      reserva_recurrente.horario == turno.horario &&
      estado != 'cancelada'
  end

  def obtener_participaciones(usuario_id)
    @repositorio_participaciones.find_by_usuario(usuario_id) || []
  rescue StandardError
    []
  end

  def obtener_estado(objeto)
    objeto.respond_to?(:estado) ? objeto.estado : nil
  end

  def dia_de_semana_de_fecha(fecha)
    dias = [DiaSemana::DOMINGO, DiaSemana::LUNES, DiaSemana::MARTES, DiaSemana::MIERCOLES,
            DiaSemana::JUEVES, DiaSemana::VIERNES, DiaSemana::SABADO]
    dias[fecha.wday]
  end
end

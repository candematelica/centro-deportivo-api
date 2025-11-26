# rubocop:disable Metrics/ClassLength
class ServicioValidadorDisponibilidadUsuario
  def initialize(repositorio_reservas_recurrentes, repositorio_reservas, repositorio_usuarios, repositorio_participaciones)
    @repositorio_reservas_recurrentes = repositorio_reservas_recurrentes
    @repositorio_reservas = repositorio_reservas
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_participaciones = repositorio_participaciones
  end

  def validar_disponibilidad(usuario_id, turno)
    if turno.respond_to?(:dia_semana)
      validar_disponibilidad_entre_recurrente(usuario_id, turno)
      validar_disponibilidad_entre_unica_y_recurrente(usuario_id, turno)
    else
      validar_disponibilidad_reservas_propias(usuario_id, turno)
      validar_disponibilidad_reservas_participadas(usuario_id, turno)
    end
  end

  private

  def validar_disponibilidad_entre_recurrente(usuario_id, turno)
    reservas_recurrentes = @repositorio_reservas_recurrentes.find_by_usuario(usuario_id) || []
    reservas_recurrentes.each do |reserva|
      next unless reserva_pertenece_a?(reserva, usuario_id)
      raise ReservaSolapadaError if reserva_recurrente_solapa?(reserva, turno)
    end
  end

  def validar_disponibilidad_reservas_participadas(usuario_id, turno)
    reservas = @repositorio_reservas.find_by_usuario(usuario_id) || []
    reservas.each do |reserva|
      raise ReservaSolapadaError if reserva_puntual_solapa?(reserva, usuario_id, turno)
    end

    participaciones = @repositorio_participaciones.find_by_usuario(usuario_id) || []
    participaciones.each do |participacion|
      raise ReservaSolapadaError if participacion_reserva_solapa?(participacion, turno)
    end
  end

  def validar_disponibilidad_reservas_propias(usuario_id, turno)
    reservas = @repositorio_reservas.find_by_usuario(usuario_id) || []
    reservas.each do |reserva|
      raise ReservaSolapadaError if reserva_puntual_solapa?(reserva, usuario_id, turno)
    end
  end

  def validar_disponibilidad_entre_unica_y_recurrente(usuario_id, turno)
    reservas = @repositorio_reservas.find_by_usuario(usuario_id) || []
    reservas_recurrentes = @repositorio_reservas_recurrentes.find_by_usuario(usuario_id) || []

    if turno.respond_to?(:dia_semana)
      check_recurrent_turno_vs_punctual_reservas(turno, reservas)
    else
      check_punctual_turno_vs_recurrent_reservas(turno, reservas_recurrentes)
    end
  end

  def check_recurrent_turno_vs_punctual_reservas(turno, reservas)
    reservas.each do |reserva|
      rturno = reserva.respond_to?(:turno) ? reserva.turno : nil
      if rturno.respond_to?(:dia_semana)
        process_recurrent_like_reserva(reserva, turno, rturno)
        next
      end

      next unless rturno.respond_to?(:fecha)

      process_punctual_reserva(reserva, turno, rturno)
    end
  end

  def check_punctual_turno_vs_recurrent_reservas(turno, reservas_recurrentes)
    return unless turno.respond_to?(:fecha)

    dia_turno = dia_de_semana_de_fecha(turno.fecha)
    reservas_recurrentes.each do |rrec|
      next unless rrec.respond_to?(:dia_semana) && rrec.respond_to?(:horario)
      raise ReservaSolapadaError if recurrent_reserva_conflicto?(dia_turno, rrec, turno)
    end
  end

  def process_recurrent_like_reserva(reserva, turno, rturno)
    hor_reserva = horario_de_reserva(reserva, rturno)
    estado = reserva.respond_to?(:estado) ? reserva.estado : nil
    raise ReservaSolapadaError if turno.dia_semana == rturno.dia_semana && turno.horario == hor_reserva && estado == Reserva::ESTADO_CONFIRMADA
  end

  def process_punctual_reserva(reserva, turno, rturno)
    dia_reserva = dia_de_semana_de_fecha(rturno.fecha)
    hor_reserva = horario_de_reserva(reserva, rturno)
    estado = reserva.respond_to?(:estado) ? reserva.estado : nil
    raise ReservaSolapadaError if turno.dia_semana == dia_reserva && turno.horario == hor_reserva && estado == Reserva::ESTADO_CONFIRMADA
  end

  def recurrent_reserva_conflicto?(dia_turno, rrec, turno)
    estado = rrec.respond_to?(:estado) ? rrec.estado : nil
    dia_turno == rrec.dia_semana && turno.respond_to?(:horario) && rrec.horario == turno.horario && estado != 'cancelada'
  end

  def horario_de_reserva(reserva, rturno)
    return reserva.horario if reserva.respond_to?(:horario)
    return rturno.horario if rturno.respond_to?(:horario)

    nil
  end

  def dia_de_semana_de_fecha(fecha)
    dias = [DiaSemana::DOMINGO, DiaSemana::LUNES, DiaSemana::MARTES, DiaSemana::MIERCOLES,
            DiaSemana::JUEVES, DiaSemana::VIERNES, DiaSemana::SABADO]
    dias[fecha.wday]
  end

  def reserva_pertenece_a?(reserva, usuario_id)
    if reserva.respond_to?(:usuario) && reserva.usuario.respond_to?(:id)
      reserva.usuario.id == usuario_id
    elsif reserva.respond_to?(:usuario_id)
      reserva.usuario_id == usuario_id
    else
      false
    end
  end

  def reserva_recurrente_solapa?(reserva, turno)
    return false unless reserva.respond_to?(:dia_semana) && reserva.respond_to?(:horario)

    estado = reserva.respond_to?(:estado) ? reserva.estado : nil
    reserva.dia_semana == turno.dia_semana && reserva.horario == turno.horario && estado != 'cancelada'
  end

  def reserva_puntual_solapa?(reserva, usuario_id, turno)
    return false unless reserva.respond_to?(:turno) && reserva.respond_to?(:usuario_id)

    estado = reserva.respond_to?(:estado) ? reserva.estado : nil
    reserva.usuario_id == usuario_id && reserva.turno == turno && estado != 'cancelada'
  end

  def participacion_reserva_solapa?(participacion, turno)
    return false unless participacion.respond_to?(:reserva) && participacion.reserva.respond_to?(:turno)

    estado = participacion.reserva.respond_to?(:estado) ? participacion.reserva.estado : nil
    participacion.reserva.turno == turno && estado != 'cancelada'
  end
end

# rubocop:enable Metrics/ClassLength

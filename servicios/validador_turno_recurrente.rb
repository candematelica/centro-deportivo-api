class ValidadorTurnoRecurrente
  def initialize(repositorio_reservas, repositorio_participaciones)
    @repositorio_reservas = repositorio_reservas
    @repositorio_participaciones = repositorio_participaciones
  end

  def validar_contra_reservas_puntuales(usuario_id, turno)
    reservas = @repositorio_reservas.find_by_usuario(usuario_id) || []
    validar_contra_reservas(turno, reservas)
    validar_contra_participaciones(usuario_id, turno)
  end

  private

  def validar_contra_reservas(turno, reservas)
    reservas.each do |reserva|
      rturno = obtener_turno_de_reserva(reserva)
      next unless rturno

      if turno_recurrente?(rturno)
        validar_reserva_tipo_recurrente(reserva, turno, rturno)
      elsif rturno.respond_to?(:fecha)
        validar_reserva_puntual(reserva, turno, rturno)
      end
    end
  end

  def validar_contra_participaciones(usuario_id, turno)
    participaciones = obtener_participaciones(usuario_id)
    participaciones.each do |participacion|
      validar_participacion_puntual(participacion, turno)
    end
  end

  def validar_participacion_puntual(participacion, turno)
    return unless participacion.respond_to?(:reserva) && participacion.reserva.respond_to?(:turno)

    reserva = participacion.reserva
    rturno = reserva.turno
    return unless rturno.respond_to?(:fecha)

    dia_reserva = dia_de_semana_de_fecha(rturno.fecha)
    horario_reserva = horario_de_reserva(reserva, rturno)
    estado = obtener_estado(reserva)

    raise ReservaSolapadaError if turno.dia_semana == dia_reserva && turno.horario == horario_reserva && estado == Reserva::ESTADO_CONFIRMADA
  end

  def validar_reserva_tipo_recurrente(reserva, turno, rturno)
    horario_reserva = horario_de_reserva(reserva, rturno)
    estado = obtener_estado(reserva)

    raise ReservaSolapadaError if turno.dia_semana == rturno.dia_semana && turno.horario == horario_reserva && estado == Reserva::ESTADO_CONFIRMADA
  end

  def validar_reserva_puntual(reserva, turno, rturno)
    dia_reserva = dia_de_semana_de_fecha(rturno.fecha)
    horario_reserva = horario_de_reserva(reserva, rturno)
    estado = obtener_estado(reserva)

    raise ReservaSolapadaError if turno.dia_semana == dia_reserva && turno.horario == horario_reserva && estado == Reserva::ESTADO_CONFIRMADA
  end

  def obtener_participaciones(usuario_id)
    @repositorio_participaciones.find_by_usuario(usuario_id) || []
  rescue StandardError
    []
  end

  def obtener_turno_de_reserva(reserva)
    reserva.respond_to?(:turno) ? reserva.turno : nil
  end

  def obtener_estado(objeto)
    objeto.respond_to?(:estado) ? objeto.estado : nil
  end

  def turno_recurrente?(turno)
    turno.respond_to?(:dia_semana) && !turno.respond_to?(:fecha)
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
end

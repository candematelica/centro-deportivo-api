class AgregarUsuarioReservaAbierta
  def initialize(repositorio_reservas, repositorio_usuarios, repositorio_participantes, servicio_enviador_notificaciones, servicio_validador_disponibilidad_usuario)
    @repositorio_reservas = repositorio_reservas
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_participantes = repositorio_participantes
    @servicio_enviador_notificaciones = servicio_enviador_notificaciones
    @servicio_validador_disponibilidad_usuario = servicio_validador_disponibilidad_usuario
  end

  def ejecutar(reserva_id, usuario_id)
    usuario = obtener_y_validar_usuario(usuario_id)
    reserva = @repositorio_reservas.find(reserva_id)
    participantes = @repositorio_participantes.find_by_reserva(reserva.id).map(&:participante)

    # Si el usuario ya figura entre los participantes, es un solapamiento
    raise ReservaSolapadaError if participantes.any? { |p| p.id == usuario.id }

    @servicio_validador_disponibilidad_usuario.validar_disponibilidad(usuario_id, reserva.turno)

    agregar_participante_si_hay_espacio(reserva, usuario, participantes)

    reserva
  end

  private

  def agregar_participante_si_hay_espacio(reserva, usuario, participantes)
    capacidad_maxima = reserva.actividad.participantes
    return unless participantes.size < capacidad_maxima

    participante_reserva = ParticipanteReserva.new(nil, reserva:, participante: usuario)
    @repositorio_participantes.save(participante_reserva)
    if (participantes.size + 1) == capacidad_maxima
      @repositorio_participantes.find_by_reserva(reserva.id)
      confirmar_reserva_abierta(reserva)
    end
  end

  def obtener_y_validar_usuario(usuario_id)
    usuario = @repositorio_usuarios.find(usuario_id)
    raise UsuarioPenalizadoError if usuario.penalizado?

    usuario
  end

  def confirmar_reserva_abierta(reserva)
    reserva.modificar_estado(Reserva::ESTADO_CONFIRMADA)
    @repositorio_reservas.save(reserva)

    participantes = @repositorio_participantes.find_by_reserva(reserva.id)
    participantes.each do |participante|
      notificacion = NotificacionReservaAbiertaCompletada.new(participante.participante, reserva)
      @servicio_enviador_notificaciones.enviar(notificacion)
    end
  end
end

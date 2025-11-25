class AgregarUsuarioReservaAbierta
  def initialize(repositorio_reservas, repositorio_usuarios, repositorio_participantes, servicio_enviador_notificaciones)
    @repositorio_reservas = repositorio_reservas
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_participantes = repositorio_participantes
    @servicio_enviador_notificaciones = servicio_enviador_notificaciones
  end

  def ejecutar(reserva_id, usuario_id)
    usuario = obtener_y_validar_usuario(usuario_id)
    reserva = @repositorio_reservas.find(reserva_id)

    participantes = @repositorio_participantes.find_by_reserva(reserva_id).map(&:participante)
    capacidad_maxima = reserva.actividad.participantes

    # Validar que hay espacio (creador + participantes < capacidad)
    if participantes.size < capacidad_maxima
      participante_reserva = ParticipanteReserva.new(nil, reserva:, participante: usuario)
      @repositorio_participantes.save(participante_reserva)
      reserva.agregar_participante(usuario.id)
      confirmar_reserva_abierta(reserva) if (participantes.size + 1) == capacidad_maxima
    end

    reserva
  end

  private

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

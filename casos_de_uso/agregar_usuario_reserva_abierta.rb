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
    # Validar que el usuario no esté ya participando en esta reserva
    validar_participacion_en_reserva(reserva, usuario)

    participantes = @repositorio_participantes.find_by_reserva(reserva.id).map(&:participante)

    agregar_participante_si_hay_espacio(reserva, usuario, participantes)

    reserva
  end

  private

  def validar_participacion_en_reserva(reserva, usuario)
    # TODO: Refactorizar este método para que no dependa de la clase ParticipanteReserva
    # se refactorizara cuando se realice la migracion de las participaciones
    participantes = @repositorio_participantes.find_by_reserva(reserva.id).map(&:participante)
    raise ReservaSolapadaError if participantes.any? { |p| p.id == usuario.id }
  end

  def agregar_participante_si_hay_espacio(reserva, usuario, participantes)
    capacidad_maxima = reserva.actividad.participantes
    return unless participantes.size < capacidad_maxima

    participante_reserva = ParticipanteReserva.new(nil, reserva:, participante: usuario)
    @repositorio_participantes.save(participante_reserva)
    reserva.agregar_participante(usuario.id)
    confirmar_reserva_abierta(reserva) if (participantes.size + 1) == capacidad_maxima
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

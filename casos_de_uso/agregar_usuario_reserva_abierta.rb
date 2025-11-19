class AgregarUsuarioReservaAbierta
  def initialize(repositorio_reservas, repositorio_usuarios, repositorio_participaciones, repositorio_actividades, centro_deportivo)
    @repositorio_reservas = repositorio_reservas
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_participaciones = repositorio_participaciones
    @repositorio_actividades = repositorio_actividades
    @centro_deportivo = centro_deportivo
  end

  def ejecutar(reserva_id, usuario_id)
    reserva = @repositorio_reservas.find(reserva_id)
    @centro_deportivo.verificar_reputacion_usuario(usuario_id)

    participantes = @centro_deportivo.obtener_participantes_de_reserva(reserva_id)
    actividad = @repositorio_actividades.find(reserva.actividad_id)
    capacidad_maxima = actividad.participantes

    # Validar que hay espacio (creador + participantes < capacidad)
    if participantes.size < capacidad_maxima
      usuario = @repositorio_usuarios.find(usuario_id)

      participante_reserva = ParticipanteReserva.new(nil, reserva:, participante: usuario)
      @repositorio_participaciones.save(participante_reserva)

      @centro_deportivo.actualizar_estado_reserva(reserva.id)
    end

    reserva_actualizada = @repositorio_reservas.find(reserva_id)
    reserva_actualizada.actividad = actividad
    reserva_actualizada
  end
end

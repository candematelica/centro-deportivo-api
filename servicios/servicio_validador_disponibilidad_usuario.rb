require_relative 'validador_turno_recurrente'
require_relative 'validador_turno_puntual'
class ServicioValidadorDisponibilidadUsuario
  def initialize(repositorio_reservas_recurrentes, repositorio_reservas, repositorio_usuarios, repositorio_participaciones)
    @repositorio_reservas_recurrentes = repositorio_reservas_recurrentes
    @repositorio_reservas = repositorio_reservas
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_participaciones = repositorio_participaciones
    @validador_turno_recurrente = ValidadorTurnoRecurrente.new(repositorio_reservas, repositorio_participaciones)
    @validador_turno_puntual = ValidadorTurnoPuntual.new(repositorio_reservas_recurrentes, repositorio_participaciones)
  end

  def validar_disponibilidad(usuario_id, turno)
    if turno_recurrente?(turno)
      validar_disponibilidad_entre_recurrente(usuario_id, turno)
    else
      validar_disponibilidad_reservas_propias(usuario_id, turno)
      validar_disponibilidad_reservas_participadas(usuario_id, turno)
    end
    validar_disponibilidad_entre_unica_y_recurrente(usuario_id, turno)
  end

  private

  def turno_recurrente?(turno)
    turno.respond_to?(:dia_semana) && !turno.respond_to?(:fecha)
  end

  def validar_disponibilidad_entre_recurrente(usuario_id, turno)
    reservas_recurrentes = @repositorio_reservas_recurrentes.find_by_usuario(usuario_id) || []
    reservas_recurrentes.each do |reserva|
      next unless reserva_pertenece_a?(reserva, usuario_id)
      raise ReservaSolapadaError if reserva_recurrente_solapa?(reserva, turno)
    end
  end

  def validar_disponibilidad_reservas_participadas(usuario_id, turno)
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
    if turno_recurrente?(turno)
      @validador_turno_recurrente.validar_contra_reservas_puntuales(usuario_id, turno)
    else
      @validador_turno_puntual.validar_contra_reservas_recurrentes(usuario_id, turno)
    end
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

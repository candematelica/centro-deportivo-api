class ServicioValidadorDisponibilidadUsuario
  def initialize(repositorio_reservas_recurrentes, repositorio_reservas, repositorio_usuarios, repositiorio_participaciones)
    @repositorio_reservas_recurrentes = repositorio_reservas_recurrentes
    @repositorio_reservas = repositorio_reservas
    @repositorio_usuarios = repositorio_usuarios
    @repositiorio_participaciones = repositiorio_participaciones
  end

  def validar_disponibilidad(usuario_id, turno)
    reservas_recurrentes = @repositorio_reservas_recurrentes.find_by_usuario(usuario_id)
    reservas_recurrentes.each do |reserva|
      raise ReservaSolapadaError if reserva.se_solapa_con?(usuario_id, turno)
    end
  end
end

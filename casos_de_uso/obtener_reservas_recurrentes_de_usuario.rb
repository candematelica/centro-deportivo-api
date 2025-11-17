class ObtenerReservasRecurrentesDeUsuario
  def initialize(reservas_recurrentes_repo)
    @reservas_recurrentes_repo = reservas_recurrentes_repo
  end

  def ejecutar(usuario_id)
    @reservas_recurrentes_repo.find_by_usuario(usuario_id)
  end
end

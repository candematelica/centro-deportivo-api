class CancelarReservaCerrada
  def initialize(repositorio_reservas, repositorio_usuarios, proveedor_fecha)
    @repositorio_reservas = repositorio_reservas
    @repositorio_usuarios = repositorio_usuarios
    @proveedor_fecha = proveedor_fecha
  end

  def ejecutar(reserva_id)
    reserva = @repositorio_reservas.find(reserva_id)
    reserva.modificar_estado(Reserva::ESTADO_CANCELADA)
    if reserva.turno.fecha == @proveedor_fecha.obtener_fecha_actual
      usuario = obtener_usuario(reserva.usuario_id)
      usuario.incrementar_ausencia(@proveedor_fecha.obtener_fecha_actual)
      @repositorio_usuarios.save(usuario)
    end
    reserva.modificar_estado(Reserva::ESTADO_CANCELADA)
    @repositorio_reservas.save(reserva)
    reserva
  end

  private

  def obtener_usuario(id_usuario)
    @repositorio_usuarios.find(id_usuario)
  rescue ObjectNotFound
    raise UsuarioNoEncontradoError
  end
end

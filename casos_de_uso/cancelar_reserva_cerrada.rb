class CancelarReservaCerrada
  def initialize(repositorio_reservas, repositorio_usuarios, proveedor_fecha)
    @repositorio_reservas = repositorio_reservas
    @repositorio_usuarios = repositorio_usuarios
    @proveedor_fecha = proveedor_fecha
  end

  def ejecutar(reserva_id)
    reserva = @repositorio_reservas.find(reserva_id)
    reserva.modificar_estado(Reserva::ESTADO_CANCELADA)
    penalizar_si_corresponde(reserva)
    @repositorio_reservas.save(reserva)
    reserva
  end

  private

  def penalizar_si_corresponde(reserva)
    turno_datetime = DateTime.parse("#{reserva.turno.fecha} #{reserva.turno.horario}")
    ahora = @proveedor_fecha.obtener_hora_actual
    if (turno_datetime - ahora.to_datetime) * 24 <= 24
      usuario = obtener_usuario(reserva.usuario_id)
      usuario.incrementar_ausencia(@proveedor_fecha.obtener_fecha_actual)
      @repositorio_usuarios.save(usuario)
    end
  end

  def obtener_usuario(id_usuario)
    @repositorio_usuarios.find(id_usuario)
  rescue ObjectNotFound
    raise UsuarioNoEncontradoError
  end
end

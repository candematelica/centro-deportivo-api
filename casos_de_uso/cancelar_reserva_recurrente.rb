class CancelarReservaRecurrente
  def initialize(repositorio_reservas_recurrentes, repositorio_usuarios, proveedor_fecha)
    @repositorio_usuarios = repositorio_usuarios
    @proveedor_fecha = proveedor_fecha
    @repositorio_reservas_recurrentes = repositorio_reservas_recurrentes
  end

  def ejecutar(reserva_id)
    reserva = @repositorio_reservas_recurrentes.find(reserva_id)
    reserva.modificar_estado(Reserva::ESTADO_CANCELADA)
    penalizar_si_corresponde(reserva)
    @repositorio_reservas_recurrentes.save(reserva)
    reserva
  end

  private

  def penalizar_si_corresponde(reserva)
    turno_datetime = DateTime.parse("#{reserva.proxima_fecha} #{reserva.horario}")
    ahora = @proveedor_fecha.obtener_hora_actual
    puts "Turno : #{turno_datetime}, Ahora: #{ahora.to_datetime}"
    if (turno_datetime - ahora.to_datetime) * 24 <= 24
      usuario = obtener_usuario(reserva.usuario.id)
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

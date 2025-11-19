class ObtenerReservasRecurrentesDeUsuario
  def initialize(proveedor_fecha, reservas_recurrentes_repo)
    @proveedor_fecha = proveedor_fecha
    @reservas_recurrentes_repo = reservas_recurrentes_repo
  end

  # TODO: Extraer lógica para permitir otro tipo de búsqueda, testear, agregar caso para "hoy"
  # tomando en cuenta horario.
  def ejecutar(usuario_id)
    @reservas_recurrentes_repo.find_by_usuario(usuario_id).map do |rr|
      agregar_proxima_fecha(rr)
    end
  end

  private

  def agregar_proxima_fecha(reserva_recurrente)
    proxima_fecha = calcular_proxima_fecha(reserva_recurrente.dia_semana)
    reserva_recurrente.proxima_fecha = proxima_fecha
    reserva_recurrente
  end

  DIAS_NUMEROS = {
    DiaSemana::DOMINGO => 0,
    DiaSemana::LUNES => 1,
    DiaSemana::MARTES => 2,
    DiaSemana::MIERCOLES => 3,
    DiaSemana::JUEVES => 4,
    DiaSemana::VIERNES => 5,
    DiaSemana::SABADO => 6
  }.freeze

  def calcular_proxima_fecha(dia_semana)
    hoy = @proveedor_fecha.obtener_fecha_actual
    dias_a_sumar = (dia_semana_a_numero(dia_semana) - hoy.wday) % 7
    dias_a_sumar = 7 if dias_a_sumar.zero?
    hoy + dias_a_sumar
  end

  def dia_semana_a_numero(dia_semana)
    DIAS_NUMEROS.fetch(dia_semana)
  end
end

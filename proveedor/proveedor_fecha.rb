class ProveedorFecha
  def obtener_fecha_actual
    Date.today
  end

  def obtener_hora_actual
    Time.now
  end
end

class ProveedorFechaTest
  def initialize
    @fecha_fija = Date.today
    @hora_fija = Time.now
  end

  def today=(date)
    @fecha_fija = date.is_a?(String) ? Date.parse(date) : date
  end

  def now=(time)
    @hora_fija = time
  end

  def obtener_fecha_actual
    @fecha_fija
  end

  def obtener_hora_actual
    @hora_fija
  end
end

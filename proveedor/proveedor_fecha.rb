class ProveedorFecha
  def obtener_fecha_actual
    Date.today
  end
end

class ProveedorFechaTest
  def initialize
    @fecha_fija = Date.today
  end

  def today=(date)
    @fecha_fija = date
  end

  def fecha_actual
    @fecha_fija
  end
end

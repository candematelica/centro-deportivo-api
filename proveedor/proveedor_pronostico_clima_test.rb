class ProveedorPronosticoClimaTest
  def initialize
    @pronostico = PronosticoClimaApto.new
  end

  def obtener_pronostico(_turno)
    @pronostico
  end

  attr_writer :pronostico
end

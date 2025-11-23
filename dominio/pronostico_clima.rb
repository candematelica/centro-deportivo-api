class PronosticoClima
  def puede_reservar
    raise NotImplementedError, 'Este método debe ser implementado por la subclase'
  end
end

class PronosticoClimaNoApto < PronosticoClima
  def puede_reservar?
    false
  end
end

class PronosticoClimaApto < PronosticoClima
  def puede_reservar?
    true
  end
end

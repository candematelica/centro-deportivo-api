class ObtenerDiasDisponiblesDeActividad
  DIAS_DISPONIBLES = DiaSemana::HABILITADOS

  # Se plantea que los días disponibles podrían depender en el "futuro" de la actividad al ser
  # ella es el primer parámetro a elegir en nuestra experiencia propuesta. Actividad > Disponibilidad
  def ejecutar(_id_actividad)
    DIAS_DISPONIBLES
  end
end

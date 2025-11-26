def obtener_dia_id_interno(dia_texto)
  {
    'lunes' => 'lunes',
    'martes' => 'martes',
    'miércoles' => 'miercoles',
    'jueves' => 'jueves',
    'viernes' => 'viernes',
    'sábado' => 'sabado',
    'domingo' => 'domingo'
  }[dia_texto]
end

def crear_reserva_recurrente_para_usuario(usuario_id, nombre_actividad, dia, horario)
  @rr_actividad = buscar_actividad_por_nombre(nombre_actividad)
  @response = faraday.post('reservas-recurrentes', {
    actividad_id: @rr_actividad[:id],
    dia_semana: obtener_dia_id_interno(dia),
    horario:,
    usuario_id:
  }.to_json, { 'CONTENT_TYPE' => 'application/json' })
end

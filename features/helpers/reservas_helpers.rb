def formatear_fecha_visible_a_iso(fecha)
  Date.strptime(fecha, '%d-%m-%Y').to_s
end

def crear_reserva_para_usuario(usuario_id, nombre_actividad, fecha, horario)
  actividad = buscar_actividad_por_nombre(nombre_actividad)
  @actividad_id = actividad.id
  @fecha = formatear_fecha_visible_a_iso(fecha)
  @horario = horario

  post '/reservas', {
    actividad_id: actividad.id,
    fecha: formatear_fecha_visible_a_iso(fecha),
    horario:,
    usuario_id:,
    tipo_reserva: 'cerrada'
  }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

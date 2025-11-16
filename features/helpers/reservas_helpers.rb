def formatear_fecha_visible_a_iso(fecha)
  Date.strptime(fecha, '%d-%m-%Y').to_s
end

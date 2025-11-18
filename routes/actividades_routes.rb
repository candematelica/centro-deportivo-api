module ActividadesRoutes
  def self.registered(app)
    app.get '/actividades/:actividad_id/dias-disponibles' do
      actividad_id = params[:actividad_id].to_i
      app.logger.debug("GET /actividades/#{actividad_id}/dias-disponibles: #{@params}")

      dias_disponibles = app.settings.obtener_dias_disponibles_de_actividad.ejecutar(actividad_id)

      status 200
      json(dias_disponibles)
    end
  end
end

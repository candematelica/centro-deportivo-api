module NotificacionesRoutes
  def self.registered(app)
    app.get '/notificaciones' do
      estado = params[:estado]
      app.logger.debug("GET /notificaciones: #{@params}")

      dias_disponibles = app.settings.obtener_dias_disponibles_de_actividad.ejecutar(estado)

      status 200
      json(dias_disponibles)
    end
  end
end

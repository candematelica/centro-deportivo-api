module NotificacionesRoutes
  def self.registered(app)
    app.get '/notificaciones' do
      estado = params[:estado]
      app.logger.debug("GET /notificaciones: #{@params}")

      notificaciones = app.settings.obtener_notificaciones.ejecutar(estado)
      respuesta = []
      notificaciones.each do |n|
        respuesta << NotificacionDto.from_notificacion(n).as_json
      end

      status 200
      json(respuesta)
    end
  end
end

module NotificacionesRoutes
  def self.registered(app)
    register_get_notificaciones(app)
    register_post_consumir_notificaciones_pendientes(app)
  end

  def self.register_get_notificaciones(app)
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

  def self.register_post_consumir_notificaciones_pendientes(app)
    app.post '/notificaciones/consumir-pendientes' do
      app.logger.debug('POST /notificaciones/consumir-pendientes')

      notificaciones = app.settings.consumir_notificaciones_pendientes.ejecutar
      respuesta = []
      notificaciones.each do |n|
        respuesta << NotificacionDto.from_notificacion(n).as_json
      end

      status 200
      json(respuesta)
    end
  end
end

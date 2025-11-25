module TestRoutes
  def self.registered(app)
    register_get_proveedor_fecha(app)
    register_post_proveedor_fecha(app)
    register_delete_proveedor_fecha(app)
    register_get_proveedor_pronostico_clima(app)
    register_post_proveedor_pronostico_clima(app)
    register_delete_proveedor_pronostico_clima(app)
  end

  def self.register_get_proveedor_fecha(app)
    app.get '/test/proveedor-fecha' do
      app.logger.debug("GET /test/proveedor-fecha: #{@params}")

      fecha_actual = app.settings.proveedor_fecha.obtener_fecha_actual

      status 200
      json({ mocked: app.settings.proveedor_fecha.is_a?(ProveedorFechaTest), fecha_actual:, hora_actual: app.settings.proveedor_fecha.obtener_hora_actual })
    end
  end

  def self.register_post_proveedor_fecha(app) # rubocop:disable Metrics/AbcSize
    app.post '/test/proveedores/fecha' do
      app.logger.debug("GET /test/proveedor-fecha: #{@params}")

      app.settings.proveedor_fecha = ProveedorFechaTest.new unless app.settings.proveedor_fecha.is_a?(ProveedorFechaTest)

      fecha = Date.parse(params[:fecha_actual])
      app.settings.proveedor_fecha.today = fecha
      app.settings.proveedor_fecha.now = Time.new(fecha.year, fecha.month, fecha.day, *params[:hora_actual].split(':').map(&:to_i), 0)
    end
  end

  def self.register_delete_proveedor_fecha(app)
    app.delete '/test/proveedores/fecha' do
      app.logger.debug("DELETE /test/proveedor-fecha: #{@params}")

      app.settings.proveedor_fecha = ProveedorFecha.new
    end
  end

  def self.register_get_proveedor_pronostico_clima(app)
    app.get '/test/proveedores/pronostico-clima' do
      if settings.proveedor_pronostico_clima.is_a?(ProveedorPronosticoClimaTest)
        json({ estado: 'mocked', pronosticos: settings.proveedor_pronostico_clima.pronosticos.map do |turno, pronostico|
                                                { fecha: turno.fecha, horario: turno.horario, apto: pronostico.is_a?(PronosticoClimaApto) }
                                              end })
      else
        json({ estado: 'real' })
      end
    end
  end

  def self.register_post_proveedor_pronostico_clima(app) # rubocop:disable Metrics/AbcSize
    app.post '/test/proveedores/pronostico-clima' do
      app.settings.proveedor_pronostico_clima = ProveedorPronosticoClimaTest.new unless app.settings.proveedor_pronostico_clima.is_a?(ProveedorPronosticoClimaTest)

      app.settings.proveedor_pronostico_clima.agregar_pronostico(
        Turno.new(@params[:horario], Date.parse(@params[:fecha])),
        @params[:apto] ? PronosticoClimaApto.new : PronosticoClimaNoApto.new
      )

      status 201
      json({ pronosticos: app.settings.proveedor_pronostico_clima.pronosticos.map { |turno, pronostico| { fecha: turno.fecha, horario: turno.horario, apto: pronostico.is_a?(PronosticoClimaApto) } } })
    end
  end

  def self.register_delete_proveedor_pronostico_clima(app)
    app.delete '/test/proveedores/pronostico-clima' do
      app.settings.proveedor_pronostico_clima = ProveedorPronosticoClimaWeatherApi.new(ENV['WEATHER_API_TOKEN'], app.settings.logger)
    end
  end
end

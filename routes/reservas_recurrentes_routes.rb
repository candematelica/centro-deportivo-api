module ReservasRecurrentesRoutes
  def self.registered(app) # rubocop:disable Metrics/AbcSize
    app.post '/reservas_recurrentes' do
      app.logger.debug("POST /reservas_recurrentes: #{@params}")

      reserva_recurrente = app.settings.crear_reserva_recurrente.ejecutar(
        params[:usuario_id].to_i,
        params[:actividad_id].to_i,
        params[:dia_semana],
        params[:horario]
      )

      status 201
      ReservaRecurrenteDto.from_reserva_recurrente(reserva_recurrente).to_json
    rescue CentroDeportivoError => e
      status 400
      mensaje = obtener_mensaje_segun_excepcion(e) || 'Error al crear la reserva recurrente.'
      json({ error: mensaje })
    end

    app.get '/usuarios/:id_usuario/reservas_recurrentes' do
      id_usuario = params[:id_usuario].to_i
      app.logger.debug("GET /usuarios/#{id_usuario}/reservas_recurrentes: #{@params}")

      reservas_recurrentes = app.settings.obtener_reservas_recurrentes_de_usuario.ejecutar(id_usuario)
      respuesta = reservas_recurrentes.map do |rr|
        ReservaRecurrenteDto.from_reserva_recurrente(rr).as_json
      end

      status 200
      json(respuesta)
    rescue CentroDeportivoError => e
      status 400
      mensaje = obtener_mensaje_segun_excepcion(e) || 'Error al obtener las reservas recurrentes del usuario.'
      json({ error: mensaje })
    end
  end
end

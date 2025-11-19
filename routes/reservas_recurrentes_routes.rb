module ReservasRecurrentesRoutes
  def self.registered(app)
    register_post_reservas_recurrentes(app)
    register_get_reservas_recurrentes_usuario(app)
    register_get_horarios_recurrentes_disponibles(app)
    register_put_reservas_recurrentes(app)
  end

  def self.register_post_reservas_recurrentes(app) # rubocop:disable Metrics/AbcSize
    app.post '/reservas-recurrentes' do
      app.logger.debug("POST /reservas-recurrentes: #{@params}")

      reserva_recurrente = app.settings.crear_reserva_recurrente.ejecutar(
        params[:usuario_id].to_i,
        params[:actividad_id].to_i,
        params[:dia_semana],
        params[:horario]
      )

      status 201
      ReservaRecurrenteDto.from_reserva_recurrente(reserva_recurrente).to_json
    end
  end

  def self.register_get_reservas_recurrentes_usuario(app)
    app.get '/usuarios/:id_usuario/reservas-recurrentes' do
      id_usuario = params[:id_usuario].to_i
      app.logger.debug("GET /usuarios/#{id_usuario}/reservas-recurrentes: #{@params}")

      reservas_recurrentes = app.settings.obtener_reservas_recurrentes_de_usuario.ejecutar(id_usuario)
      respuesta = reservas_recurrentes.map do |rr|
        ReservaRecurrenteDto.from_reserva_recurrente(rr).as_json
      end

      status 200
      json(respuesta)
    end
  end

  def self.register_get_horarios_recurrentes_disponibles(app)
    app.get '/actividades/:actividad_id/horarios-recurrentes-disponibles' do
      actividad_id = params[:actividad_id].to_i
      dia_semana = params[:dia_semana]

      app.logger.debug("GET /actividades/#{actividad_id}/horarios-recurrentes-disponibles: #{@params}")

      horarios_disponibles = app.settings.buscar_horarios_recurrentes_disponibles.ejecutar(
        actividad_id,
        dia_semana
      )

      status 200
      json(horarios_disponibles)
    end
  end

  def self.register_put_reservas_recurrentes(app)
    app.put '/reservas-recurrentes/:id/estado/cancelada' do
      id = params['id'].to_i
      app.logger.debug("PUT /reservas-recurrentes/#{id}/estado/cancelada: #{@params}")

      reserva_recurrente_cancelada = app.settings.cancelar_reserva_recurrente.ejecutar(id)

      status 200
      ReservaRecurrenteDto.from_reserva_recurrente(reserva_recurrente_cancelada).to_json
    end
  end
end

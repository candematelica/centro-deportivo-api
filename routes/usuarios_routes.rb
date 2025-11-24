module UsuariosRoutes
  def self.registered(app)
    register_post_usuarios(app)
  end

  def self.register_post_usuarios(app) # rubocop:disable Metrics/AbcSize
    app.post '/usuarios' do
      app.logger.debug("POST /usuarios: #{@params}")

      usuario = app.settings.registrar_usuario.ejecutar(
        params[:email],
        params[:nombre],
        params[:username],
        params[:telegram_chat_id]
      )

      status 201
      UsuarioDto.from_usuario(usuario).to_json
    end
  end
end

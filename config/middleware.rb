class LogMiddleware
  def initialize(app)
    @app = app
  end

  def call(env)
    correlation_id = Rack::Request.new(env).env['HTTP_CID'] || "cid:#{UUID.new.generate}"
    Thread.current[:cid] = correlation_id

    SemanticLogger.tagged(correlation_id) do
      @app.call(env)
    end
  end
end

class AuthMiddleware
  RUTAS_PUBLICAS = ['/openapi.json', '/swagger', '/version', '/'].freeze

  def initialize(app)
    @app = app
  end

  def call(env)
    request = Rack::Request.new(env)

    # Permitir acceso público a rutas de documentación y requests OPTIONS (CORS preflight)
    return @app.call(env) if ruta_publica?(request.path) || request.request_method == 'OPTIONS'

    auth_header = request.get_header('HTTP_AUTHORIZATION')

    if auth_header&.start_with?('Bearer ')
      token = auth_header.split(' ').last

      return [403, { 'Content-Type' => 'application/json' }, [{ error: 'Token inválido' }.to_json]] if token_invalido?(token)

    else
      return [401, { 'Content-Type' => 'application/json' }, [{ error: 'Autorización requerida' }.to_json]]
    end

    @app.call(env)
  end

  private

  def ruta_publica?(path)
    RUTAS_PUBLICAS.include?(path)
  end

  def token_invalido?(token)
    expected_token = ENV['AUTH_TOKEN']

    expected_token.nil? || expected_token.empty? || token != expected_token
  end
end

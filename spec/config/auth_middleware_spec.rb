require 'spec_helper'
require 'rack/test'
require_relative '../../config/middleware'

describe AuthMiddleware do
  let(:app_inner) do
    ->(_env) { [200, { 'Content-Type' => 'application/json' }, [{ mensaje: 'OK' }.to_json]] }
  end

  let(:middleware) { described_class.new(app_inner) }

  before(:each) do
    ENV['AUTH_TOKEN'] = 'test_token_123'
  end

  after(:each) do
    ENV.delete('AUTH_TOKEN')
  end

  def build_env(method, path, headers = {})
    env = Rack::MockRequest.env_for(path, method:)
    headers.each { |key, value| env["HTTP_#{key.upcase.tr('-', '_')}"] = value }
    env
  end

  describe 'rutas públicas' do
    it 'permite acceso a rutas públicas sin token', :aggregate_failures do
      env = build_env('GET', '/openapi.json')
      status, = middleware.call(env)
      expect(status).to eq(200)

      env = build_env('GET', '/swagger')
      status, = middleware.call(env)
      expect(status).to eq(200)

      env = build_env('GET', '/version')
      status, = middleware.call(env)
      expect(status).to eq(200)
    end
  end

  describe 'rutas protegidas' do
    it 'retorna 401 si no se proporciona token' do
      env = build_env('GET', '/usuarios')
      status, _headers, body = middleware.call(env)
      response_body = JSON.parse(body.first)
      expect(status).to eq(401)
      expect(response_body['error']).to eq('Autorización requerida')
    end

    it 'retorna 401 si el token está vacío' do
      env = build_env('GET', '/usuarios', { 'Authorization' => '' })
      status, _headers, body = middleware.call(env)
      response_body = JSON.parse(body.first)
      expect(status).to eq(401)
      expect(response_body['error']).to eq('Autorización requerida')
    end

    it 'retorna 403 cuando el token no coincide' do
      env = build_env('GET', '/usuarios', { 'Authorization' => 'Bearer token_incorrecto' })
      status, _headers, body = middleware.call(env)
      response_body = JSON.parse(body.first)
      expect(status).to eq(403)
      expect(response_body['error']).to eq('Token inválido')
    end

    it 'retorna 401 si no tiene prefijo Bearer' do
      env = build_env('GET', '/usuarios', { 'Authorization' => 'test_token_123' })
      status, _headers, body = middleware.call(env)
      response_body = JSON.parse(body.first)
      expect(status).to eq(401)
      expect(response_body['error']).to eq('Autorización requerida')
    end

    it 'permite el acceso' do
      env = build_env('GET', '/usuarios', { 'Authorization' => 'Bearer test_token_123' })
      status, _headers, body = middleware.call(env)
      response_body = JSON.parse(body.first)
      expect(status).to eq(200)
      expect(response_body['mensaje']).to eq('OK')
    end
  end
end

require 'sinatra'
require 'sinatra/json'
require 'sequel'
require 'sinatra/custom_logger'
require 'uuid'
require_relative './config/configuration'
require_relative './config/middleware'
require_relative './lib/version'
ENV['TZ'] = 'America/Argentina/Buenos_Aires'
Dir[File.join(__dir__, 'dominio', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'persistencia', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'dtos', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'proveedor', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'errors', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'routes', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'casos_de_uso', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'servicios', '*.rb')].each { |file| require file }

CARPETA_VISTAS = 'vistas'.freeze
FILEPATH_RELATIVO_OPENAPI = './openapi.json'.freeze

# Clase utilitaria para switchear entre proveedores en tests,
# y que los servicios siempre referencien al proveedor actual
# mediante este proxy.
class ProveedorPronosticoClimaProxy
  def initialize(proveedor_proc)
    @proveedor_proc = proveedor_proc
  end

  def method_missing(method, *args, &block)
    @proveedor_proc.call.send(method, *args, &block)
  end

  def respond_to_missing?(method, include_private = false)
    @proveedor_proc.call.respond_to?(method, include_private) || super
  end
end

configure do # rubocop:disable Metrics/BlockLength
  customer_logger = Configuration.logger
  DB = Configuration.db # rubocop:disable  Lint/ConstantDefinitionInBlock
  DB.loggers << customer_logger
  set :logger, customer_logger
  set :default_content_type, :json
  set :environment, ENV['APP_MODE'].to_sym
  set :views, File.join(__dir__, CARPETA_VISTAS)
  set :show_exceptions, false
  set :raise_errors, false
  use LogMiddleware
  use AuthMiddleware if ENV['APP_MODE'] != 'test'
  use RetryMiddleware

  # Setup proveedores
  set :provider_fecha, ENV['APP_MODE'] == 'test' ? ProveedorFechaTest.new : ProveedorFecha.new
  set :proveedor_pronostico_clima, ENV['APP_MODE'] == 'test' ? ProveedorPronosticoClimaTest.new : ProveedorPronosticoClimaWeatherApi.new(ENV['WEATHER_API_TOKEN'], settings.logger)
  set :proveedor_pronostico_clima_proxy, ProveedorPronosticoClimaProxy.new(-> { settings.proveedor_pronostico_clima })

  # Setup Repositorios
  set :repositorio_actividades, RepositorioActividades.new
  set :repositorio_usuarios, RepositorioUsuarios.new
  set :repositorio_reservas, RepositorioReservas.new(settings.repositorio_actividades)
  set :repositorio_participaciones, RepositorioParticipantesReserva.new(
    settings.repositorio_usuarios,
    settings.repositorio_reservas
  )
  set :repositorio_reservas_recurrentes, RepositorioReservasRecurrentes.new(
    settings.repositorio_usuarios,
    settings.repositorio_actividades
  )
  set :repositorio_canchas, RepositorioCanchas.new
  set :repositorio_notificaciones, RepositorioNotificaciones.new(
    settings.repositorio_usuarios,
    settings.repositorio_reservas
  )

  # Setup servicios
  set :servicio_enviador_notificaciones, ServicioEnviadorNotificaciones.new(
    settings.repositorio_notificaciones
  )
  set :servicio_buscador_canchas_disponibles, ServicioBuscadorCanchasDisponibles.new(
    settings.repositorio_canchas,
    settings.repositorio_reservas,
    settings.repositorio_reservas_recurrentes,
    settings.repositorio_participaciones,
    settings.servicio_enviador_notificaciones
  )

  set :servicio_validador_disponibilidad_usuario, ServicioValidadorDisponibilidadUsuario.new(
    settings.repositorio_reservas_recurrentes,
    settings.repositorio_reservas,
    settings.repositorio_usuarios,
    settings.repositorio_participaciones
  )

  # Setup CentroDeportivo + Casos de Uso
  set :centro_deportivo, CentroDeportivo.new(
    settings.repositorio_usuarios,
    settings.repositorio_actividades,
    settings.repositorio_canchas,
    settings.provider_fecha,
    settings.repositorio_reservas,
    settings.repositorio_participaciones,
    settings.repositorio_reservas_recurrentes
  )
  set :crear_reserva, CrearReserva.new(
    settings.provider_fecha,
    settings.repositorio_reservas,
    settings.repositorio_usuarios,
    settings.repositorio_actividades,
    settings.repositorio_participaciones,
    settings.proveedor_pronostico_clima_proxy,
    settings.servicio_buscador_canchas_disponibles
  )
  set :crear_reserva_recurrente,
      CrearReservaRecurrente.new(settings.provider_fecha,
                                 settings.repositorio_reservas_recurrentes,
                                 settings.repositorio_actividades,
                                 settings.repositorio_usuarios,
                                 settings.servicio_buscador_canchas_disponibles,
                                 settings.servicio_validador_disponibilidad_usuario)
  set :obtener_reservas_recurrentes_de_usuario, ObtenerReservasRecurrentesDeUsuario.new(
    settings.provider_fecha,
    settings.repositorio_reservas_recurrentes
  )
  set :buscar_horarios_recurrentes_disponibles, BuscarHorariosRecurrentesDisponibles.new(
    settings.repositorio_actividades,
    settings.servicio_buscador_canchas_disponibles
  )
  set :obtener_dias_disponibles_de_actividad, ObtenerDiasDisponiblesDeActividad.new
  set :obtener_reservas_usuario, ObtenerReservasUsuario.new(
    settings.repositorio_reservas,
    settings.repositorio_usuarios,
    settings.repositorio_participaciones,
    settings.repositorio_actividades,
    settings.centro_deportivo
  )
  set :agregar_usuario_a_reserva_abierta, AgregarUsuarioReservaAbierta.new(
    settings.repositorio_reservas,
    settings.repositorio_usuarios,
    settings.repositorio_participaciones,
    settings.servicio_enviador_notificaciones
  )
  set :cancelar_reserva_recurrente, CancelarReservaRecurrente.new(
    settings.repositorio_reservas_recurrentes,
    settings.repositorio_usuarios,
    settings.provider_fecha
  )
  set :cancelar_reserva_cerrada, CancelarReservaCerrada.new(
    settings.repositorio_reservas,
    settings.repositorio_usuarios,
    settings.provider_fecha
  )
  set :modificar_fin_penalizacion, ModificarFinPenalizacion.new(
    settings.repositorio_usuarios
  )
  set :obtener_notificaciones, ObtenerNotificaciones.new(
    settings.repositorio_notificaciones
  )
  set :registrar_usuario, RegistrarUsuario.new(
    settings.repositorio_usuarios
  )
  set :consumir_notificaciones_pendientes, ConsumirNotificacionesPendientes.new(
    settings.repositorio_notificaciones
  )
end

def habilitar_cors(response)
  response.headers['Access-Control-Allow-Origin'] = '*'
  response.headers['Access-Control-Allow-Methods'] = 'GET, POST, PUT, DELETE, OPTIONS, PATCH'
  response.headers['Access-Control-Allow-Headers'] = 'Origin, Content-Type, Accept, Authorization'
end

before do
  habilitar_cors(response)

  if !request.body.nil? && request.body.size.positive?
    request.body.rewind
    @params = JSON.parse(request.body.read, symbolize_names: true)
  end
end

def centro_deportivo
  settings.centro_deportivo
end

options '*' do
  habilitar_cors(response)
  200
end

def servir_swagger
  erb :swagger
end

get '/version' do
  logger.debug("version requested #{Thread.current[:cid]}")

  # Query simple para confirmar conexión con BD
  settings.repositorio_actividades.all

  json({ version: Version.current })
end

get '/' do
  json({ equipo: 'viento' })
end

post '/reset' do
  RepositorioActividades.new.delete_all
  RepositorioUsuarios.new.delete_all
  RepositorioCanchas.new.delete_all
  settings.repositorio_reservas.delete_all
  settings.repositorio_notificaciones.delete_all
  settings.proveedor_pronostico_clima.limpiar_pronosticos if ENV['APP_MODE'] == 'test'
  status 200
end

get '/usuarios' do
  logger.debug("GET /usuarios: #{@params}")
  usuarios = centro_deportivo.usuarios
  respuesta = []
  usuarios.map { |u| respuesta << UsuarioDto.from_usuario(u).as_json }
  status 200
  json(respuesta)
end

get '/usuarios/por-username/:username' do
  username = params[:username]
  logger.debug("GET /usuarios/por-username/#{username}: #{@params}")
  usuario = centro_deportivo.obtener_usuario_por_username(username)
  status 200
  UsuarioDto.from_usuario(usuario).to_json
end

post '/actividades' do
  logger.debug("POST /actividades: #{@params}")
  actividad = centro_deportivo.crear_actividad(@params[:nombre], @params[:participantes], @params[:precio])

  status 201
  ActividadDto.from_actividad(actividad).to_json
end

get '/actividades' do
  logger.debug("GET /actividades: #{@params}")
  actividades = centro_deportivo.buscar_actividades
  respuesta = []
  actividades.map { |a| respuesta << ActividadDto.from_actividad(a).as_json }
  status 200
  json(respuesta)
end

get '/actividades/:actividad' do
  actividad_id = params[:actividad]
  logger.debug("GET /actividades/#{actividad_id}: #{@params}")
  actividad = centro_deportivo.obtener_actividad_por_nombre(actividad_id)
  status 200
  ActividadDto.from_actividad(actividad).to_json
end

post '/canchas' do
  logger.debug("POST /canchas: #{@params}")
  cancha = centro_deportivo.crear_cancha(@params[:id_actividad])
  status 201
  CanchaDto.from_actividad(cancha).to_json
end

get '/canchas' do
  logger.debug("GET /canchas: #{@params}")
  canchas = centro_deportivo.buscar_canchas
  respuesta = []
  canchas.map { |c| respuesta << CanchaDto.from_actividad(c).as_json }
  status 200
  json(respuesta)
end

get '/openapi.json' do
  status 200
  send_file File.join(__dir__, FILEPATH_RELATIVO_OPENAPI)
end

get '/swagger' do
  content_type 'text/html'
  status 200
  servir_swagger
end

get '/actividades/:id_actividad/fechas-disponibles' do
  fechas_disponibles = centro_deportivo.buscar_fechas_disponibles(params[:id_actividad].to_i)
  status 200
  json(fechas_disponibles)
end

get '/actividades/:id_actividad/horarios-disponibles' do
  id_actividad = params[:id_actividad].to_i
  fecha = params[:fecha]
  logger.debug("GET /actividades/#{id_actividad}/horarios-disponibles: #{@params}")
  horarios_disponibles = centro_deportivo.buscar_horarios_disponibles(id_actividad, fecha)
  status 200
  json(horarios_disponibles)
end

post '/reservas' do
  logger.debug("POST /reservas: #{@params}")
  reserva = settings.crear_reserva.ejecutar(
    @params[:usuario_id],
    @params[:actividad_id],
    Date.parse(@params[:fecha]),
    @params[:horario],
    @params[:tipo_reserva]
  )
  status 201
  ReservaDto.from_reserva(reserva).to_json
end

get '/reservas' do
  logger.debug("GET /reservas: #{@params}")
  reservas = centro_deportivo.obtener_reservas
  respuesta = []
  reservas.map { |r| respuesta << ReservaDto.from_reserva(r).as_json }
  status 200
  json(respuesta)
end

get '/usuarios/:id_usuario/reservas' do
  id_usuario = params[:id_usuario].to_i
  logger.debug("GET /usuarios/#{id_usuario}/reservas: #{@params}")
  reservas = settings.obtener_reservas_usuario.ejecutar(id_usuario)
  respuesta = []
  reservas.map do |r|
    participantes_inscriptos = r.tipo == ReservaAbierta::TIPO ? centro_deportivo.obtener_participantes_de_reserva(r.id).size : nil
    respuesta << ReservaDto.from_reserva(r, participantes_inscriptos).as_json
  end
  status 200
  json(respuesta)
end

get '/actividades/:actividad_id/reservas-abiertas' do
  actividad_id = params['actividad_id'].to_i
  logger.debug("GET /actividades/#{actividad_id}/reservas-abiertas: #{@params}")
  reservas_abiertas = centro_deportivo.obtener_reservas_abiertas(actividad_id)
  respuesta = []
  reservas_abiertas.map do |r|
    participantes_inscriptos = centro_deportivo.obtener_participantes_de_reserva(r.id).size
    respuesta << ReservaDto.from_reserva(r, participantes_inscriptos).as_json
  end
  status 200
  json(respuesta)
end

get '/usuarios/:id_usuario' do
  id_usuario = params[:id_usuario].to_i
  logger.debug("GET /usuarios/#{id_usuario}: #{@params}")
  usuario = centro_deportivo.obtener_usuario(id_usuario)
  status 200
  UsuarioDto.from_usuario(usuario).to_json
end

put '/reservas/:id/estado/ausente' do
  id_reserva = params['id'].to_i
  logger.debug("PUT /reservas/#{id_reserva}/estado/ausente: #{@params}")

  reserva_actualizada = centro_deportivo.confirmar_ausencia(id_reserva)

  status 200
  ReservaDto.from_reserva(reserva_actualizada).to_json
end

post '/usuarios/:id_usuario/despenalizar' do
  id_usuario = params['id_usuario'].to_i
  logger.debug("POST /usuarios/#{id_usuario}/despenalizar: #{@params}")

  usuario_despenalizado = centro_deportivo.despenalizar_usuario(id_usuario)

  status 200
  UsuarioDto.from_usuario(usuario_despenalizado).to_json
end

put '/reservas/:id/estado/cancelada' do
  id_reserva = params['id'].to_i
  logger.debug("PUT /reservas/#{id_reserva}/estado/cancelada: #{@params}")

  reserva_actualizada = settings.cancelar_reserva_cerrada.ejecutar(id_reserva)

  status 200
  ReservaDto.from_reserva(reserva_actualizada).to_json
end

put '/usuarios/:id_usuario/penalizacion' do
  id_usuario = params['id_usuario'].to_i
  begin
    fecha_str = @params[:fin_penalizacion]
    nueva_fecha = Date.strptime(fecha_str, '%d-%m-%Y')
  rescue StandardError => e
    logger.debug("Error al parsear la fecha: #{fecha_str} - #{e.message}")
    status 400
    return json({ error: 'El formato de la fecha debe ser dd-mm-aaaa.' })
  end
  logger.debug("PUT /usuarios/#{id_usuario}/reputacion: #{@params}")
  usuario_actualizado = settings.modificar_fin_penalizacion.ejecutar(id_usuario, nueva_fecha)

  status 200
  UsuarioDto.from_usuario(usuario_actualizado).to_json
end

post '/reservas/:reserva_id/abiertas' do
  id_reserva = params['reserva_id'].to_i
  id_usuario = @params[:usuario_id].to_i
  logger.debug("POST /reservas/#{id_reserva}/abiertas: #{@params}")
  reserva_actualizada = settings.agregar_usuario_a_reserva_abierta.ejecutar(id_reserva, id_usuario)
  status 200
  ReservaDto.from_reserva(reserva_actualizada).to_json
end

get '/test/proveedores/pronostico-clima' do
  if settings.proveedor_pronostico_clima.is_a?(ProveedorPronosticoClimaTest)
    json({ estado: 'mocked', pronosticos: settings.proveedor_pronostico_clima.pronosticos.map do |turno, pronostico|
                                            { fecha: turno.fecha, horario: turno.horario, apto: pronostico.is_a?(PronosticoClimaApto) }
                                          end })
  else
    json({ estado: 'real' })
  end
end

post '/test/proveedores/pronostico-clima' do
  settings.proveedor_pronostico_clima = ProveedorPronosticoClimaTest.new unless settings.proveedor_pronostico_clima.is_a?(ProveedorPronosticoClimaTest)

  settings.proveedor_pronostico_clima.agregar_pronostico(
    Turno.new(@params[:horario], Date.parse(@params[:fecha])),
    @params[:apto] ? PronosticoClimaApto.new : PronosticoClimaNoApto.new
  )

  status 201
  json({ pronosticos: settings.proveedor_pronostico_clima.pronosticos.map { |turno, pronostico| { fecha: turno.fecha, horario: turno.horario, apto: pronostico.is_a?(PronosticoClimaApto) } } })
end

delete '/test/proveedores/pronostico-clima' do
  settings.proveedor_pronostico_clima = ProveedorPronosticoClimaWeatherApi.new(ENV['WEATHER_API_TOKEN'], settings.logger)
end

def obtener_mensaje_segun_excepcion(error)
  {
    ActividadNoEncontradaError => 'No se encontró la actividad especificada.',
    HorarioNoDisponibleError => 'El horario seleccionado no está disponible.',
    UsuarioNoEncontradoError => 'No se encontró el usuario especificado.',
    FechaReservaFuturaError => 'La fecha de la reserva es futura.',
    NoEsPosibleConfirmarAusencia => 'No es posible confirmar la ausencia para esta reserva.',
    UsuarioPenalizadoError => 'No es posible realizar la reserva por baja reputación.',
    TipoDeReservaInvalidoError => 'Tipo de reserva no válido.',
    ReservaYaConfirmadaError => 'La reserva ya ha alcanzado su capacidad máxima.',
    ReservaNoEncontradaError => 'No se encontró la reserva especificada.',
    CondicionClimaticaNoAptaParaReservaError => 'Las condiciones climáticas no son aptas para realizar la reserva.',
    ReservaSolapadaError => 'Ya tienes una reserva para el turno seleccionado.'
  }[error.class]
end

error do |error|
  if error.is_a?(CentroDeportivoError)
    mensaje = obtener_mensaje_segun_excepcion(error) || 'Ocurrió un error en el centro deportivo.'
    status 400
    logger.debug("CentroDeportivoError manejado: #{error.class} - #{error.message}")
    return json({ error_code: error.class.to_s, error: mensaje })
  end

  logger.error("Error inesperado: #{error.class} - #{error.message} - #{error.backtrace.join("\n")}")
  status 500

  json({ error: 'Error interno del servidor.' })
end

register ReservasRecurrentesRoutes
register ActividadesRoutes
register NotificacionesRoutes
register UsuariosRoutes

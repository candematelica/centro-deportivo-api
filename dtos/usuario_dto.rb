class UsuarioDto
  attr_accessor :id, :email, :nombre, :username, :reputacion, :fin_penalizacion, :telegram_chat_id

  # rubocop:disable Metrics/ParameterLists
  def initialize(
    id:,
    email:,
    nombre:,
    username:,
    reputacion:,
    telegram_chat_id:,
    fin_penalizacion: nil
  )
    @id = id
    @email = email
    @nombre = nombre
    @username = username
    @reputacion = reputacion
    @fin_penalizacion = fin_penalizacion
    @telegram_chat_id = telegram_chat_id
  end
  # rubocop:enable Metrics/ParameterLists

  def as_json(*_args)
    {
      id: @id,
      nombre: @nombre,
      username: @username,
      email: @email,
      reputacion: @reputacion,
      fin_penalizacion: @fin_penalizacion,
      telegram_chat_id: @telegram_chat_id
    }
  end

  def to_json(*_args)
    as_json.to_json
  end

  def self.from_usuario(usuario)
    new(
      id: usuario.id,
      email: usuario.email,
      nombre: usuario.nombre,
      username: usuario.username,
      reputacion: usuario.reputacion.puntaje,
      fin_penalizacion: usuario.reputacion.fin_penalizacion,
      telegram_chat_id: usuario.telegram_chat_id
    )
  end
end

class UsuarioDto
  attr_accessor :id, :email, :nombre, :username, :reputacion, :fin_penalizacion

  # rubocop:disable Metrics/ParameterLists
  def initialize(id, email, nombre, username, reputacion, fin_penalizacion = nil)
    @id = id
    @email = email
    @nombre = nombre
    @username = username
    @reputacion = reputacion
    @fin_penalizacion = fin_penalizacion
  end
  # rubocop:enable Metrics/ParameterLists

  def as_json(*_args)
    {
      id: @id,
      nombre: @nombre,
      username: @username,
      email: @email,
      reputacion: @reputacion,
      fin_penalizacion: @fin_penalizacion
    }
  end

  def to_json(*_args)
    as_json.to_json
  end

  def self.from_usuario(usuario)
    new(
      usuario.id,
      usuario.email,
      usuario.nombre,
      usuario.username,
      usuario.reputacion.puntaje,
      usuario.reputacion.fin_penalizacion
    )
  end
end

class UsuarioDto
  attr_accessor :id, :email, :nombre, :username, :reputacion

  def initialize(id, email, nombre, username, reputacion)
    @id = id
    @email = email
    @nombre = nombre
    @username = username
    @reputacion = reputacion
  end

  def as_json(*_args)
    {
      id: @id,
      nombre: @nombre,
      username: @username,
      email: @email,
      reputacion: @reputacion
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
      usuario.reputacion
    )
  end
end

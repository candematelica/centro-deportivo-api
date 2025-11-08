class UsuarioDto
  attr_accessor :id, :email, :nombre, :username

  def initialize(id, email, nombre, username)
    @id = id
    @email = email
    @nombre = nombre
    @username = username
  end

  def to_json(*_args)
    {
      id: @id,
      nombre: @nombre,
      username: @username,
      email: @email
    }.to_json
  end

  def self.from_usuario(usuario)
    new(
      usuario.id,
      usuario.email,
      usuario.nombre,
      usuario.username
    )
  end
end

class RegistrarUsuario
  def initialize(repositorio_usuarios)
    @repositorio_usuarios = repositorio_usuarios
  end

  def ejecutar(email, nombre, username, telegram_chat_id)
    usuario = Usuario.new(email, nombre, username)
    usuario.telegram_chat_id = telegram_chat_id
    @repositorio_usuarios.save(usuario)
    usuario
  end
end

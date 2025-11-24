class ModificarFinPenalizacion
  def initialize(repositorio_usuarios)
    @repositorio_usuarios = repositorio_usuarios
  end

  def ejecutar(id_usuario, nueva_fecha_fin_penalizacion)
    usuario = @repositorio_usuarios.find(id_usuario)
    raise UsuarioNoEncontradoError unless usuario

    usuario.actualizar_fin_penalizacion(nueva_fecha_fin_penalizacion)
    @repositorio_usuarios.save(usuario)
    usuario
  end
end

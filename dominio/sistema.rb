class Sistema
  def initialize(repositorio_usuarios, repositorio_actividades)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_actividades = repositorio_actividades
  end

  def crear_usuario(email, nombre, username)
    usuario = Usuario.new(email, nombre, username)
    @repositorio_usuarios.save(usuario)
    usuario
  end

  def usuarios
    @repositorio_usuarios.all
  end

  def crear_actividad(nombre, participantes, precio)
    actividad = Actividad.new(nombre, participantes, precio)
    @repositorio_actividades.save(actividad)
    actividad
  end

  def buscar_actividades
    @repositorio_actividades.all
  end
end

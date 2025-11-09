class SistemaError < StandardError; end
class ActividadNoEncontradaError < SistemaError; end

class Sistema
  def initialize(repositorio_usuarios, repositorio_actividades, repositorio_canchas)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_actividades = repositorio_actividades
    @repositorio_canchas = repositorio_canchas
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

  def crear_cancha(id_actividad)
    @repositorio_actividades.find(id_actividad)
    cancha = Cancha.new(id_actividad)
    @repositorio_canchas.save(cancha)
    cancha
  rescue ObjectNotFound
    raise ActividadNoEncontradaError
  end

  def buscar_canchas
    @repositorio_canchas.all
  end
end

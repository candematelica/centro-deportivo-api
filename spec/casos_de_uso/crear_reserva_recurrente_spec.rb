require_relative '../../casos_de_uso/crear_reserva_recurrente'

describe CrearReservaRecurrente do # rubocop:disable RSpec/MultipleMemoizedHelpers
  let(:proveedor_fecha) { ProveedorFechaTest.new }
  let(:repositorio_usuarios) { instance_double('RepositorioUsuarios') }
  let(:repositorio_reservas_recurrentes) { instance_double('RepositorioReservasRecurrentes') }
  let(:repositorio_actividades) { instance_double('RepositorioActividades') }
  let(:servicio_buscador_canchas_disponibles) { instance_double('ServicioBuscadorCanchasDisponibles') }
  let(:servicio_validador_disponibilidad_usuario) { instance_double('ServicioValidadorDisponibilidadUsuario') }
  let(:caso_de_uso) do
    described_class.new(
      proveedor_fecha,
      repositorio_reservas_recurrentes,
      repositorio_actividades,
      repositorio_usuarios,
      servicio_buscador_canchas_disponibles,
      servicio_validador_disponibilidad_usuario
    )
  end

  def registrar_double_usuario(id = 1)
    usuario = instance_double('Usuario', id:)
    allow(repositorio_usuarios).to receive(:find).with(id).and_return(usuario)
    usuario
  end

  def registrar_double_actividad(id = 1)
    actividad = instance_double('Actividad', id:)
    allow(repositorio_actividades).to receive(:find).with(id).and_return(actividad)
    actividad
  end

  def registrar_doubles_actividad_con_cancha(cancha: nil, actividad_id: 1)
    actividad = registrar_double_actividad(actividad_id)

    if cancha.nil?
      allow(servicio_buscador_canchas_disponibles).to receive(:obtener_cancha_recurrente_a_asignar).with(
        actividad,
        TurnoRecurrente.new('19:00', DiaSemana::LUNES)
      ).and_raise(HorarioNoDisponibleError)
    else
      allow(servicio_buscador_canchas_disponibles).to receive(:obtener_cancha_recurrente_a_asignar).with(
        actividad,
        TurnoRecurrente.new('19:00', DiaSemana::LUNES)
      ).and_return(cancha)
    end

    actividad
  end

  it 'crea una reserva recurrente exitosamente' do
    usuario = registrar_double_usuario
    actividad = registrar_doubles_actividad_con_cancha(cancha: instance_double('Cancha', id: 1))
    allow(repositorio_reservas_recurrentes).to receive(:save)
    allow(repositorio_reservas_recurrentes).to receive(:find_by_usuario).with(usuario.id).and_return([])
    allow(usuario).to receive(:resetear_penalizacion_si_expiro).with(proveedor_fecha.obtener_fecha_actual)
    allow(servicio_validador_disponibilidad_usuario).to receive(:validar_disponibilidad)

    expect(caso_de_uso.ejecutar(1, 1, 'lunes', '19:00')).to have_attributes(
      usuario:, actividad:, dia_semana: 'lunes', horario: '19:00', cancha_id: 1
    )
  end

  it 'lanza error si el horario no esta disponible' do
    registrar_doubles_actividad_con_cancha
    usuario = registrar_double_usuario
    allow(repositorio_reservas_recurrentes).to receive(:find_by_usuario).with(usuario.id).and_return([])
    allow(usuario).to receive(:resetear_penalizacion_si_expiro).with(proveedor_fecha.obtener_fecha_actual)
    allow(servicio_validador_disponibilidad_usuario).to receive(:validar_disponibilidad)

    expect do
      caso_de_uso.ejecutar(1, usuario.id, DiaSemana::LUNES, '19:00')
    end.to raise_error(HorarioNoDisponibleError)
  end

  it 'lanza error si la reserva recurrente se solapa con otra existente' do
    usuario = registrar_double_usuario
    actividad = registrar_doubles_actividad_con_cancha(cancha: instance_double('Cancha', id: 1))
    # validator should raise ReservaSolapadaError when overlap detected
    allow(servicio_validador_disponibilidad_usuario).to receive(:validar_disponibilidad).and_raise(ReservaSolapadaError)
    allow(usuario).to receive(:resetear_penalizacion_si_expiro).with(proveedor_fecha.obtener_fecha_actual)

    expect do
      caso_de_uso.ejecutar(usuario.id, actividad.id, DiaSemana::LUNES, '19:00')
    end.to raise_error(ReservaSolapadaError)
  end
end

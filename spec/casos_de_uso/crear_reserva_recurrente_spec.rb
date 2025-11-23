require_relative '../../casos_de_uso/crear_reserva_recurrente'

describe CrearReservaRecurrente do # rubocop:disable RSpec/MultipleMemoizedHelpers
  let(:proveedor_fecha) { ProveedorFechaTest.new }
  let(:repositorio_usuarios) { instance_double('RepositorioUsuarios') }
  let(:repositorio_reservas_recurrentes) { instance_double('RepositorioReservasRecurrentes') }
  let(:repositorio_actividades) { instance_double('RepositorioActividades') }
  let(:repositorio_canchas) { instance_double('RepositorioCanchas') }
  let(:repositorio_reservas) { instance_double('RepositorioReservas') }
  let(:caso_de_uso) do
    described_class.new(
      proveedor_fecha,
      repositorio_reservas_recurrentes,
      repositorio_actividades,
      repositorio_usuarios,
      repositorio_canchas,
      repositorio_reservas
    )
  end

  def registrar_doubles_actividad_con_canchas(canchas:, actividad_id: 1) # rubocop:disable Metrics/AbcSize
    actividad = instance_double('Actividad', id: actividad_id)
    allow(repositorio_actividades).to receive(:find).with(actividad_id).and_return(actividad)

    canchas = canchas.times.map { |i| instance_double('Cancha', id: i + 1, id_actividad: actividad_id) }
    allow(repositorio_canchas).to receive(:find_by_actividad).with(actividad_id).and_return(canchas)

    canchas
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

  it 'crea una reserva recurrente exitosamente' do
    usuario = registrar_double_usuario
    actividad = registrar_double_actividad
    allow(repositorio_canchas).to receive(:find_by_actividad).with(1).and_return([instance_double('Cancha', id: 1)])
    allow(repositorio_reservas_recurrentes).to receive(:find_by_dia_semana_y_canchas).and_return([])
    allow(repositorio_reservas).to receive(:find_by_dia_y_canchas).and_return([])
    allow(repositorio_reservas_recurrentes).to receive(:save)
    allow(usuario).to receive(:resetear_penalizacion_si_expiro).with(proveedor_fecha.obtener_fecha_actual)

    expect(caso_de_uso.ejecutar(1, 1, 'lunes', '19:00')).to have_attributes(
      usuario:, actividad:, dia_semana: 'lunes', horario: '19:00', cancha_id: 1
    )
  end

  it 'lanza error si el horario no esta disponible' do
    canchas = registrar_doubles_actividad_con_canchas(canchas: 2)
    usuario = registrar_double_usuario

    allow(repositorio_reservas).to receive(:find_by_dia_y_canchas).with(DiaSemana::LUNES, canchas).and_return([])

    allow(repositorio_reservas_recurrentes).to receive(:find_by_dia_semana_y_canchas)
      .with(DiaSemana::LUNES, canchas).and_return([instance_double('ReservaRecurrente', horario: '19:00', cancha_id: 1),
                                                   instance_double('ReservaRecurrente', horario: '19:00', cancha_id: 2)])
    allow(usuario).to receive(:resetear_penalizacion_si_expiro).with(proveedor_fecha.obtener_fecha_actual)

    expect do
      caso_de_uso.ejecutar(1, usuario.id, DiaSemana::LUNES, '19:00')
    end.to raise_error(HorarioNoDisponibleError)
  end
end

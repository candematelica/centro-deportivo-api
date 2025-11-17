require_relative '../../casos_de_uso/crear_reserva_recurrente'

describe CrearReservaRecurrente do
  let(:proveedor_fecha) { ProveedorFechaTest.new }
  let(:usuarios_repo) { instance_double('RepositorioUsuarios') }
  let(:reservas_recurrentes_repo) { instance_double('RepositorioReservasRecurrentes') }
  let(:actividades_repo) { instance_double('RepositorioActividades') }
  let(:caso_de_uso) { described_class.new(proveedor_fecha, reservas_recurrentes_repo, actividades_repo, usuarios_repo) }

  it 'crea una reserva recurrente exitosamente' do
    usuario = instance_double('Usuario', id: 1)
    actividad = instance_double('Actividad', id: 1)
    allow(actividades_repo).to receive(:find).with(1).and_return(actividad)
    allow(usuarios_repo).to receive(:find).with(1).and_return(usuario)
    allow(reservas_recurrentes_repo).to receive(:save)

    reserva_recurrente = caso_de_uso.ejecutar(1, 1, 'lunes', '19:00')
    expect(reserva_recurrente).to have_attributes(
      usuario:, actividad:, dia_semana: 'lunes',
      horario: '19:00', cancha_id: 1
    )
  end
end

require 'spec_helper'
require_relative '../../dominio/centro_deportivo'
require_relative '../../dominio/usuario'
require_relative '../../dominio/actividad'
require_relative '../../dominio/reserva'
require_relative '../../dominio/turno'
require_relative '../../proveedor/proveedor_fecha'

# rubocop:disable RSpec/MultipleMemoizedHelpers
describe CentroDeportivo do
  let(:repositorio_usuarios) { instance_double('RepositorioUsuarios') }
  let(:repositorio_actividades) { instance_double('RepositorioActividades') }
  let(:repositorio_canchas) { instance_double('RepositorioCanchas') }
  let(:proveedor_fecha) { ProveedorFechaTest.new }
  let(:repositorio_reservas) { instance_double('RepositorioReservas') }
  let(:repositorio_participante_reserva) { instance_double('RepositorioParticipanteReserva') }
  let(:repositorio_reservas_recurrentes) { instance_double('RepositorioReservasRecurrentes') }
  let(:centro_deportivo) do
    described_class.new(
      repositorio_usuarios,
      repositorio_actividades,
      repositorio_canchas,
      proveedor_fecha,
      repositorio_reservas,
      repositorio_participante_reserva,
      repositorio_reservas_recurrentes
    )
  end

  describe '#crear_usuario' do
    it 'crea un nuevo usuario y lo guarda en el repositorio' do
      email = 'usuario@example.com'
      nombre = 'Usuario Ejemplo'
      username = 'usuario123'
      allow(repositorio_usuarios).to receive(:save)
      usuario = centro_deportivo.crear_usuario(email, nombre, username)
      expect(usuario).to have_attributes(email:, nombre:, username:)
    end
  end

  describe 'crear_actividad' do
    it 'crea una nueva actividad y la persiste' do
      nombre = 'Tenis'
      participantes = 2
      precio = 1000.0
      allow(repositorio_actividades).to receive(:save)
      actividad = centro_deportivo.crear_actividad(nombre, participantes, precio)
      expect(actividad).to have_attributes(nombre:, participantes:, precio:)
    end
  end

  describe 'buscar_actividades' do
    it 'devuelve todas las actividades' do
      actividad1 = Actividad.new('Tenis', 2, 1000.0)
      actividad2 = Actividad.new('Fútbol 5', 10, 2500.0)
      allow(repositorio_actividades).to receive(:all).and_return([actividad1, actividad2])
      actividades = centro_deportivo.buscar_actividades
      expect(actividades).to contain_exactly(actividad1, actividad2)
    end
  end

  describe 'crear_cancha' do
    it 'crea una nueva cancha y la persiste' do
      id_actividad = 1
      allow(repositorio_actividades).to receive(:find).with(id_actividad).and_return(Actividad.new('Tenis', 2, 1000.0, id_actividad))
      allow(repositorio_canchas).to receive(:save)
      cancha = centro_deportivo.crear_cancha(id_actividad)
      expect(cancha).to have_attributes(id_actividad:)
    end

    it 'lanza un error si la actividad no existe' do
      id_actividad = 999
      allow(repositorio_actividades).to receive(:find).with(id_actividad).and_raise(ObjectNotFound.new(Actividad, id_actividad))
      expect { centro_deportivo.crear_cancha(id_actividad) }.to raise_error(ActividadNoEncontradaError)
    end
  end

  describe 'buscar_canchas' do
    it 'devuelve todas las canchas' do
      cancha1 = Cancha.new(1, 1)
      cancha2 = Cancha.new(2, 2)
      allow(repositorio_canchas).to receive(:all).and_return([cancha1, cancha2])
      canchas = centro_deportivo.buscar_canchas
      expect(canchas).to contain_exactly(cancha1, cancha2)
    end
  end

  describe 'buscar_horarios_disponibles' do
    it 'devuelve todos los horarios posibles si no hay reservas' do
      allow(repositorio_actividades).to receive(:find).with(1).and_return(Actividad.new('Tenis', 2, 1000.0, 1))
      allow(repositorio_canchas).to receive(:find_by_actividad).with(1).and_return([Cancha.new(1, 1)])
      allow(repositorio_reservas).to receive(:find_by_fecha_cancha_ids).with([1], Date.new(2025, 11, 20)).and_return([])
      allow(repositorio_reservas_recurrentes).to receive(:find_by_dia_semana_y_canchas)
        .with('jueves', [an_instance_of(Cancha)])
        .and_return([])
      expect(centro_deportivo.buscar_horarios_disponibles(1, Date.new(2025, 11, 20))).to eq(
        ['08:00', '09:00', '10:00', '11:00', '12:00', '13:00', '14:00', '15:00', '16:00', '17:00', '18:00', '19:00', '20:00', '21:00', '22:00']
      )
    end

    it 'devuelve un error si la actividad no existe' do
      id_actividad = 999
      fecha = Date.new(2025, 11, 20)
      allow(repositorio_actividades).to receive(:find).with(id_actividad).and_raise(ObjectNotFound.new(Actividad, id_actividad))
      expect { centro_deportivo.buscar_horarios_disponibles(id_actividad, fecha) }.to raise_error(ActividadNoEncontradaError)
    end

    # rubocop :disable RSpec/ExampleLength
    it 'devuelve solo los horarios disponibles si hay reservas para una sola cancha' do
      proveedor_fecha.today = Date.new(2025, 11, 20)
      allow(repositorio_actividades).to receive(:find).with(1).and_return(Actividad.new('Tenis', 2, 1000.0, 1))
      allow(repositorio_canchas).to receive(:find_by_actividad).with(1).and_return([Cancha.new(1, 1)])
      allow(repositorio_reservas_recurrentes).to receive(:find_by_dia_semana_y_canchas)
        .with('jueves', array_including(an_instance_of(Cancha)))
        .and_return([])
      reservas = [Reserva.new(1, Turno.new('10:00', proveedor_fecha.obtener_fecha_actual), 1, 1),
                  Reserva.new(1, Turno.new('11:00', proveedor_fecha.obtener_fecha_actual), 1, 1),
                  Reserva.new(1, Turno.new('15:00', proveedor_fecha.obtener_fecha_actual), 1, 1)]

      allow(repositorio_reservas).to receive(:find_by_fecha_cancha_ids)
        .with([1], proveedor_fecha.obtener_fecha_actual).and_return(reservas)

      expect(centro_deportivo.buscar_horarios_disponibles(1, proveedor_fecha.obtener_fecha_actual)).to eq(
        ['08:00', '09:00', '12:00', '13:00', '14:00', '16:00', '17:00', '18:00', '19:00', '20:00', '21:00', '22:00']
      )
    end

    it 'devuelve solo los horarios disponibles para múltiples canchas' do
      proveedor_fecha.today = Date.new(2025, 11, 20)
      allow(repositorio_actividades).to receive(:find).with(1).and_return(Actividad.new('Tenis', 2, 1000.0, 1))
      allow(repositorio_canchas).to receive(:find_by_actividad).with(1).and_return([Cancha.new(1, 1), Cancha.new(1, 2)])
      allow(repositorio_reservas_recurrentes).to receive(:find_by_dia_semana_y_canchas)
        .with('jueves', array_including(an_instance_of(Cancha)))
        .and_return([])
      reservas = [Reserva.new(1, Turno.new('10:00', proveedor_fecha.obtener_fecha_actual), 1, 1),
                  Reserva.new(1, Turno.new('10:00', proveedor_fecha.obtener_fecha_actual), 2, 2),
                  Reserva.new(1, Turno.new('15:00', proveedor_fecha.obtener_fecha_actual), 1, 1)]

      allow(repositorio_reservas).to receive(:find_by_fecha_cancha_ids)
        .with([1, 2], proveedor_fecha.obtener_fecha_actual).and_return(reservas)

      expect(centro_deportivo.buscar_horarios_disponibles(1, proveedor_fecha.obtener_fecha_actual)).to eq(
        ['08:00', '09:00', '11:00', '12:00', '13:00', '14:00', '15:00', '16:00', '17:00', '18:00', '19:00', '20:00', '21:00', '22:00']
      )
    end

    # rubocop :enable RSpec/ExampleLength
  end

  describe 'buscar_fechas_disponibles' do
    it 'devuelve los próximos días disponibles para reserva' do
      id_actividad = 1
      fecha_actual = Date.new(2024, 1, 1)
      allow(repositorio_actividades).to receive(:find).with(id_actividad).and_return(Actividad.new('Tenis', 2, 1000.0, id_actividad))
      allow(proveedor_fecha).to receive(:obtener_fecha_actual).and_return(fecha_actual)
      dias_disponibles = centro_deportivo.buscar_fechas_disponibles(id_actividad)
      expect(dias_disponibles.map(&:to_s)).to eq(
        %w[2024-01-01 2024-01-02 2024-01-03 2024-01-04 2024-01-05 2024-01-06 2024-01-07]
      )
    end

    it 'devuelve un error si la actividad no existe' do
      id_actividad = 999
      allow(repositorio_actividades).to receive(:find).with(id_actividad).and_raise(ObjectNotFound.new(Actividad, id_actividad))
      expect { centro_deportivo.buscar_fechas_disponibles(id_actividad) }.to raise_error(ActividadNoEncontradaError)
    end
  end

  describe 'reservar' do
    it 'realiza una reserva cerrada correctamente' do # rubocop:disable RSpec/ExampleLength
      canchas = [Cancha.new(1, 1)]
      allow(repositorio_usuarios).to receive(:find).with(1).and_return(Usuario.new('juan@gmail.com', 'Juan', 'juan123', 1))
      allow(repositorio_usuarios).to receive(:save)
      allow(repositorio_reservas).to receive(:find).with(1)
      allow(repositorio_actividades).to receive(:find).with(1).and_return(Actividad.new('Tenis', 2, 1000.0, 1))
      allow(repositorio_canchas).to receive(:find_by_actividad).with(1).and_return(canchas)
      allow(repositorio_reservas).to receive(:find_by_fecha_cancha_ids).with([1], Date.new(2025, 1, 9)).and_return([])
      allow(repositorio_reservas).to receive(:find_by_fecha_horario_cancha_ids).with([1], Date.new(2025, 1, 9), '10:00').and_return([])
      allow(repositorio_reservas_recurrentes).to receive(:find_by_dia_semana_y_canchas).with(DiaSemana::JUEVES, canchas).and_return([])
      allow(repositorio_reservas).to receive(:save)
      allow(repositorio_participante_reserva).to receive(:save)
      reserva = centro_deportivo.reservar(1, Date.new(2025, 1, 9), '10:00', 1, Reserva::RESERVA_CERRADA)
      expect(reserva).to have_attributes(actividad_id: 1, fecha: Date.new(2025, 1, 9), horario: '10:00', usuario_id: 1, tipo: Reserva::RESERVA_CERRADA)
    end

    it 'devuelve un error si la actividad no existe' do
      id_actividad = 999
      fecha = Date.new(2025, 1, 9)
      horario = '10:00'
      usuario = Usuario.new('juan@gmail.com', 'Juan', 'juan123', 1)
      allow(repositorio_actividades).to receive(:find).with(id_actividad).and_raise(ObjectNotFound.new(Actividad, id_actividad))
      allow(repositorio_usuarios).to receive(:find).with(1).and_return(usuario)
      expect { centro_deportivo.reservar(id_actividad, fecha, horario, 1, Reserva::RESERVA_CERRADA) }.to raise_error(ActividadNoEncontradaError)
    end

    it 'devuelve un error si el horario no está disponible' do
      canchas = [Cancha.new(1, 1)]
      allow(repositorio_usuarios).to receive(:find).with(1).and_return(Usuario.new('juan@gmail.com', 'Juan', 'juan123', 1))
      allow(repositorio_usuarios).to receive(:find).with(2).and_return(Usuario.new('juan@gmail.com', 'Juan', 'juan123', 2))
      allow(repositorio_actividades).to receive(:find).with(1).and_return(Actividad.new('Tenis', 2, 1000.0, 1))
      allow(repositorio_canchas).to receive(:find_by_actividad).with(1).and_return(canchas)
      allow(repositorio_reservas).to receive(:find_by_fecha_cancha_ids).with([1], Date.new(2025, 1, 9)).and_return([Reserva.new(1, Turno.new('10:00', Date.new(2025, 1, 9)), 2, 1)])
      allow(repositorio_reservas).to receive(:find_by_fecha_horario_cancha_ids).with([1], Date.new(2025, 1, 9), '10:00').and_return([])
      allow(repositorio_reservas_recurrentes).to receive(:find_by_dia_semana_y_canchas).with(DiaSemana::JUEVES, canchas).and_return([])
      expect { centro_deportivo.reservar(1, Date.new(2025, 1, 9), '10:00', 1, Reserva::RESERVA_CERRADA) }.to raise_error(HorarioNoDisponibleError)
    end

    it 'devuelve un error si el horario no es válido' do
      allow(repositorio_usuarios).to receive(:find).with(1).and_return(Usuario.new('agustin', 'Agustin', 'agustin123', 1))
      allow(repositorio_actividades).to receive(:find).with(1).and_return(Actividad.new('Tenis', 2, 1000.0, 1))
      allow(repositorio_canchas).to receive(:find_by_actividad).with(1).and_return([Cancha.new(1, 1)])
      expect { centro_deportivo.reservar(1, Date.new(2025, 1, 9), '07:00', 1, Reserva::RESERVA_CERRADA) }.to raise_error(HorarioNoDisponibleError)
      expect { centro_deportivo.reservar(1, Date.new(2025, 1, 9), '10:30', 1, Reserva::RESERVA_CERRADA) }.to raise_error(HorarioNoDisponibleError)
      expect { centro_deportivo.reservar(1, Date.new(2025, 1, 9), '23:00', 1, Reserva::RESERVA_CERRADA) }.to raise_error(HorarioNoDisponibleError)
    end

    it 'realiza una reserva abierta correctamente' do # rubocop:disable RSpec/ExampleLength
      canchas = [Cancha.new(1, 1)]
      usuario = Usuario.new('juan@gmail.com', 'Juan', 'juan123', 1)
      allow(repositorio_usuarios).to receive(:find).with(1).and_return(usuario)
      allow(repositorio_usuarios).to receive(:save)
      allow(repositorio_actividades).to receive(:find).with(1).and_return(Actividad.new('Tenis', 2, 1000.0, 1))
      allow(repositorio_canchas).to receive(:find_by_actividad).with(1).and_return(canchas)
      allow(repositorio_reservas).to receive(:find_by_fecha_cancha_ids).with([1], Date.new(2025, 1, 9)).and_return([])
      allow(repositorio_reservas_recurrentes).to receive(:find_by_dia_semana_y_canchas).with(DiaSemana::JUEVES, canchas).and_return([])
      allow(repositorio_reservas).to receive(:save)
      allow(repositorio_participante_reserva).to receive(:save)

      reserva = centro_deportivo.reservar(1, Date.new(2025, 1, 9), '10:00', 1, Reserva::RESERVA_ABIERTA)
      expect(reserva).to have_attributes(actividad_id: 1, fecha: Date.new(2025, 1, 9), horario: '10:00', usuario_id: 1, tipo: Reserva::RESERVA_ABIERTA)
    end
  end

  describe 'obtener_reservas' do
    it 'devuelve todas las reservas' do
      proveedor_fecha.today = Date.new(2025, 1, 1)
      reserva1 = Reserva.new(1, Turno.new('10:00', Date.new(2025, 1, 9)), 1, 1)
      reserva2 = Reserva.new(2, Turno.new('11:00', Date.new(2025, 1, 10)), 2, 2)
      allow(repositorio_reservas).to receive(:all).and_return([reserva1, reserva2])
      reservas = centro_deportivo.obtener_reservas
      expect(reservas).to contain_exactly(reserva1, reserva2)
    end
  end

  describe 'obtener_reservas_de_usuario' do
    it 'devuelve las reservas de un usuario específico' do
      proveedor_fecha.today = Date.new(2025, 1, 1)
      reserva1 = Reserva.new(1, Turno.new('10:00', Date.new(2025, 1, 9)), 1, 1)
      reserva2 = Reserva.new(1, Turno.new('11:00', Date.new(2025, 1, 10)), 1, 2)
      allow(repositorio_actividades).to receive(:find).with(1).and_return(Actividad.new('Tenis', 2, 1000.0, 1))
      allow(repositorio_reservas).to receive(:find_by_usuario).with(1).and_return([reserva1, reserva2])
      reservas = centro_deportivo.obtener_reservas_de_usuario(1)
      expect(reservas).to contain_exactly(reserva1, reserva2)
    end

    it 'obtiene el estado actualizado de asistencia de las reservas pasadas' do
      proveedor_fecha.today = Date.new(2025, 1, 11)

      reserva_asistida = Reserva.new(1, Turno.new('10:00', Date.new(2025, 1, 10)), 1, 1)
      reserva_confirmada = Reserva.new(1, Turno.new('11:00', Date.new(2025, 1, 12)), 1, 2)

      allow(repositorio_actividades).to receive(:find).with(1).and_return(Actividad.new('Tenis', 2, 1000.0, 1))
      allow(repositorio_reservas).to receive(:find_by_usuario).with(1).and_return([reserva_asistida, reserva_confirmada])
      allow(repositorio_reservas).to receive(:save).with(reserva_asistida)

      reservas = centro_deportivo.obtener_reservas_de_usuario(1)

      expect(reservas.first.estado).to eq(Reserva::ESTADO_ASISTIDA)
      expect(reservas.last.estado).to eq(Reserva::ESTADO_CONFIRMADA)
    end
  end

  describe 'actualizar_reserva' do
    it 'actualiza el estado de una reserva existente' do
      reserva = Reserva.new(1, Turno.new('10:00', Date.new(2025, 1, 9)), 1, 1)
      allow(repositorio_reservas).to receive(:find).with(1).and_return(reserva)

      expect(repositorio_reservas).to receive(:save).with(reserva)
      expect { centro_deportivo.actualizar_reserva(1, Reserva::ESTADO_CANCELADA) }.not_to raise_error
      expect(reserva.estado).to eq(Reserva::ESTADO_CANCELADA)
    end
  end

  describe 'confirmar_ausencia' do
    it 'confirma la inasistencia de una reserva' do
      proveedor_fecha.today = Date.new(2025, 11, 2)
      usuario = Usuario.new('juan@gmail.com', 'Juan', 'juan123', 1)
      reserva = Reserva.new(1, Turno.new('10:00', Date.new(2025, 1, 1)), 1, 1)
      allow(repositorio_reservas).to receive(:find).with(1).and_return(reserva)
      allow(repositorio_usuarios).to receive(:find).with(1).and_return(usuario)
      allow(repositorio_usuarios).to receive(:save)

      expect(repositorio_reservas).to receive(:save).with(reserva)
      centro_deportivo.confirmar_ausencia(1)
      expect(reserva.estado).to eq('ausente')
    end

    it 'lanza un error si la fecha de la reserva aun no ha pasado' do
      proveedor_fecha.today = Date.new(2024, 11, 1)
      reserva = Reserva.new(1, Turno.new('10:00', Date.new(2024, 11, 2)), 1, 1)
      allow(repositorio_reservas).to receive(:find).with(1).and_return(reserva)

      expect { centro_deportivo.confirmar_ausencia(1) }.to raise_error(FechaReservaFuturaError)
    end

    it 'si el usuario alcanza la reputacion de penalizacion se le aplica' do
      proveedor_fecha.today = Date.new(2025, 11, 2)
      usuario = Usuario.new('juan@gmail.com', 'Juan', 'juan123', 1, 10, 7)

      allow(repositorio_reservas).to receive(:find).with(1).and_return(Reserva.new(1, Turno.new('10:00', Date.new(2025, 1, 1)), 1, 1))
      allow(repositorio_usuarios).to receive(:find).with(1).and_return(usuario)
      allow(repositorio_usuarios).to receive(:save)
      allow(repositorio_reservas).to receive(:save)

      centro_deportivo.confirmar_ausencia(1)
      expect(usuario.fin_penalizacion).to eq(proveedor_fecha.obtener_fecha_actual + 30)
    end

    it 'lanza un error si la reserva está en estado ausente' do
      proveedor_fecha.today = Date.new(2025, 11, 2)
      reserva = Reserva.new(1, Turno.new('10:00', Date.new(2025, 1, 1)), 1, 1)
      reserva.modificar_estado(Reserva::ESTADO_AUSENTE)
      allow(repositorio_reservas).to receive(:find).with(1).and_return(reserva)

      expect { centro_deportivo.confirmar_ausencia(1) }.to raise_error(NoEsPosibleConfirmarAusencia)
    end

    it 'lanza un error si la reserva está en estado cancelada' do
      proveedor_fecha.today = Date.new(2025, 11, 2)
      reserva = Reserva.new(1, Turno.new('10:00', Date.new(2025, 1, 1)), 1, 1)
      reserva.modificar_estado(Reserva::ESTADO_CANCELADA)
      allow(repositorio_reservas).to receive(:find).with(1).and_return(reserva)

      expect { centro_deportivo.confirmar_ausencia(1) }.to raise_error(NoEsPosibleConfirmarAusencia)
    end
  end

  describe 'obtener_usuario' do
    it 'devuelve un usuario existente' do
      usuario = Usuario.new('test@example.com', 'Test User', 'testuser', 1)
      allow(repositorio_usuarios).to receive(:find).with(1).and_return(usuario)
      resultado = centro_deportivo.obtener_usuario(1)
      expect(resultado).to eq(usuario)
    end
  end

  describe 'cancelar_reserva' do
    it 'cancela una reserva existente' do
      reserva = Reserva.new(1, Turno.new('10:00', Date.new(2025, 1, 9)), 1, 1)
      allow(repositorio_reservas).to receive(:find).with(1).and_return(reserva)
      expect(repositorio_reservas).to receive(:save).with(reserva)
      centro_deportivo.cancelar_reserva(1)
      expect(reserva.estado).to eq(Reserva::ESTADO_CANCELADA)
    end
  end

  it 'lanza un error si el usuario no existe' do
    allow(repositorio_usuarios).to receive(:find).with(999).and_raise(ObjectNotFound.new(Usuario, 999))
    expect { centro_deportivo.obtener_usuario(999) }.to raise_error(UsuarioNoEncontradoError)
  end

  describe 'obtener_usuario_por_username' do
    it 'devuelve un usuario existente por su username' do
      usuario = Usuario.new('test@example.com', 'Test User', 'testuser', 1)
      allow(repositorio_usuarios).to receive(:find_by_username).with('testuser').and_return(usuario)
      resultado = centro_deportivo.obtener_usuario_por_username('testuser')
      expect(resultado).to eq(usuario)
    end
  end

  it 'lanza error si usuario tiene baja reputacion' do
    usuario = Usuario.new('agustin', 'Agustin', 'agustin123', 1, 10, 7)
    actividad = Actividad.new('Padel', 4, 1500.0, 1)
    allow(repositorio_actividades).to receive(:find).with(1).and_return(actividad)
    allow(repositorio_usuarios).to receive(:find).with(1).and_return(usuario)
    allow(repositorio_actividades).to receive(:find).with(1)
    allow(repositorio_canchas).to receive(:find_by_actividad).with(1).and_return([Cancha.new(1, 1)])
    allow(repositorio_reservas).to receive(:find_by_fecha_cancha_ids).with([1], Date.new(2025, 1, 9))
                                                                     .and_return([])
    expect { centro_deportivo.reservar(1, Date.new(2025, 1, 9), '10:00', 1, Reserva::RESERVA_CERRADA) }.to raise_error(UsuarioPenalizadoError)
  end

  describe 'despenalizar_usuario' do
    it 'despenaliza a un usuario y resetea su reputación' do
      usuario = Usuario.new('agustin', 'Agustin', 'agustin123', 1, 10, 8, Date.new(2024, 12, 31))
      allow(repositorio_usuarios).to receive(:find).with(1).and_return(usuario)
      expect(repositorio_usuarios).to receive(:save).with(usuario)
      usuario_despenalizado = centro_deportivo.despenalizar_usuario(1)
      expect(usuario_despenalizado.penalizado?).to be false
      expect(usuario_despenalizado.fin_penalizacion).to be_nil
    end
  end

  describe 'obtener_reservas_abiertas' do
    it 'devuelve las reservas abiertas incompletas para una actividad específica' do
      actividad = Actividad.new('Tenis', 2, 1000.0, 1)
      reserva1 = ReservaFactory.crear(Reserva::RESERVA_ABIERTA, 1, Turno.new('10:00', Date.new(2025, 1, 9)), 1, 1, nil, Reserva::ESTADO_INCOMPLETA)
      reserva2 = ReservaFactory.crear(Reserva::RESERVA_ABIERTA, 1, Turno.new('11:00', Date.new(2025, 1, 10)), 2, 1, nil, Reserva::ESTADO_INCOMPLETA)
      reserva3 = ReservaFactory.crear(Reserva::RESERVA_ABIERTA, 1, Turno.new('12:00', Date.new(2025, 1, 11)), 3, 1, nil, Reserva::ESTADO_CONFIRMADA)
      allow(repositorio_actividades).to receive(:find_by_nombre).with('Tenis').and_return(actividad)
      allow(repositorio_actividades).to receive(:find).with(1).and_return(actividad)
      allow(repositorio_reservas).to receive(:find_by_actividad_id).with(1).and_return([reserva1, reserva2, reserva3])
      reservas_abiertas = centro_deportivo.obtener_reservas_abiertas(1)
      expect(reservas_abiertas).to contain_exactly(reserva1, reserva2)
    end
  end

  describe 'obtener_actividad_por_nombre' do
    it 'devuelve una actividad existente por su nombre' do
      actividad = Actividad.new('Tenis', 2, 1000.0, 1)
      allow(repositorio_actividades).to receive(:find_by_nombre).with('Tenis').and_return(actividad)
      resultado = centro_deportivo.obtener_actividad_por_nombre('Tenis')
      expect(resultado).to eq(actividad)
    end

    it 'lanza un error si la actividad no existe' do
      allow(repositorio_actividades).to receive(:find_by_nombre).with('Futbol').and_return(nil)
      expect { centro_deportivo.obtener_actividad_por_nombre('Futbol') }.to raise_error(ActividadNoEncontradaError)
    end
  end

  describe 'agregar_usuario_a_reserva_abierta' do
    it 'agrega un usuario a una reserva abierta correctamente' do
      usuario = Usuario.new('agustin', 'Agustin', 'agustin123', 1, 10, 8, Date.new(2024, 12, 31))
      actividad = Actividad.new('Padel', 4, 1500.0, 1)
      reserva = ReservaFactory.crear(Reserva::RESERVA_ABIERTA, 1, Turno.new('10:00', Date.new(2025, 1, 9)), 1, 1, 1)

      allow(repositorio_usuarios).to receive(:find).with(1).and_return(usuario)
      allow(repositorio_actividades).to receive(:find).with(1).and_return(actividad)
      # Permitir múltiples llamadas a find para la misma reserva
      allow(repositorio_reservas).to receive(:find).with(1).and_return(reserva).at_least(:once)
      allow(repositorio_reservas).to receive(:save).with(reserva)
      allow(repositorio_participante_reserva).to receive(:find_by_reserva).with(1).and_return([])
      allow(repositorio_participante_reserva).to receive(:save)

      expect { centro_deportivo.agregar_usuario_a_reserva_abierta(1, 1) }.not_to raise_error
    end
  end
end
# rubocop:enable RSpec/MultipleMemoizedHelpers

require_relative '../../casos_de_uso/obtener_dias_disponibles_de_actividad'

describe ObtenerDiasDisponiblesDeActividad do
  let(:caso_de_uso) { described_class.new }

  it 'obtiene los días disponibles de una actividad' do
    expect(caso_de_uso.ejecutar(1)).to eq(DiaSemana::HABILITADOS)
  end
end

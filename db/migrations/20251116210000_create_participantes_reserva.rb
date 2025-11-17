Sequel.migration do
  up do
    create_table(:participantes_reserva) do
      primary_key :id
      Integer :reserva_id
      String :participantes_id
      Date :fecha
      String :horario
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:participantes_reserva)
  end
end

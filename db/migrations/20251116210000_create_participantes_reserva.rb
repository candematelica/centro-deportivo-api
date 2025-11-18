Sequel.migration do
  up do
    create_table(:participantes_reserva) do
      primary_key :id
      Integer :reserva_id
      Integer :participante_id
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:participantes_reserva)
  end
end

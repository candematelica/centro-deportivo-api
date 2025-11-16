Sequel.migration do
  up do
    alter_table(:reservas) do
      add_column :tipo_reserva, String
    end
  end

  down do
    alter_table(:reservas) do
      drop_column :tipo_reserva
    end
  end
end

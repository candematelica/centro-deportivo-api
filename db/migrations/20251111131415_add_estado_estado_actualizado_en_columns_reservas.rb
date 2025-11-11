Sequel.migration do
  up do
    alter_table(:reservas) do
      add_column :estado, String
      add_column :estado_actualizado_en, DateTime
    end
  end

  down do
    alter_table(:reservas) do
      drop_column :estado
      drop_column :estado_actualizado_en
    end
  end
end

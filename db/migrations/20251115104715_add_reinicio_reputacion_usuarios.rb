Sequel.migration do
  up do
    alter_table(:usuarios) do
      add_column :fin_penalizacion, Date
    end
  end

  down do
    alter_table(:usuarios) do
      drop_column :fin_penalizacion
    end
  end
end

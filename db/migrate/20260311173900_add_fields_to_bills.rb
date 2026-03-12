class AddFieldsToBills < ActiveRecord::Migration[7.1]
  def change
    add_column :bills, :start_date, :date
    add_column :bills, :end_date, :date
    add_column :bills, :description, :text
  end
end

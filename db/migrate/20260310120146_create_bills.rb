class CreateBills < ActiveRecord::Migration[7.1]
  def change
    create_table :bills, id: :uuid do |t|
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.integer :bill_type, null: false
      t.integer :status, null: false, default: 0
      t.references :employee, null: false, foreign_key: true, type: :uuid
      t.references :approved_by, foreign_key: { to_table: :users }, type: :uuid
      t.text :rejection_reason
      t.integer :lock_version, default: 0, null: false

      t.timestamps
    end

    add_index :bills, :status
    add_index :bills, :bill_type
  end
end

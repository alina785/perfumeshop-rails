class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :user, null: true, foreign_key: true
      t.string :number
      t.string :status
      t.string :contact_name
      t.string :contact_phone
      t.string :contact_email
      t.string :delivery_type
      t.string :city
      t.string :delivery_point
      t.string :payment_method
      t.decimal :shipping_cost, precision: 10, scale: 2
      t.decimal :total, precision: 10, scale: 2
      t.text :comment
      t.boolean :paid

      t.timestamps
    end
  end
end

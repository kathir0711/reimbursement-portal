class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable, :rememberable,
         :validatable, :lockable, :timeoutable

  enum role: { employee: 0, admin: 1 }

  has_one :employee, dependent: :nullify

  validates :name, presence: true
  validates :role, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }

  def admin?
    role == 'admin'
  end

  def employee?
    role == 'employee'
  end
end

class Employee < ApplicationRecord
  belongs_to :department
  belongs_to :user, optional: true
  has_many :bills, dependent: :restrict_with_error

  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :designation, presence: true

  def full_name
    "#{first_name} #{last_name}"
  end
end

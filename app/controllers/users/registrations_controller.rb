class Users::RegistrationsController < Devise::RegistrationsController
  def create
    super do |user|
      if user.persisted? && user.employee? && user.employee.blank?
        department = Department.first_or_create!(name: "General")
        name_parts = user.name.to_s.split(" ", 2)
        first_name = name_parts.first.presence || "Employee"
        last_name  = name_parts.last.presence || "User"
        last_name  = "User" if name_parts.length == 1

        Employee.create!(
          user:        user,
          first_name:  first_name,
          last_name:   last_name,
          email:       user.email,
          designation: "Employee",
          department:  department
        )
      end
    end
  end

  protected

  def sign_up_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation, :role)
  end

  def after_sign_up_path_for(resource)
    bills_path
  end

  def after_sign_in_path_for(resource)
    bills_path
  end
end

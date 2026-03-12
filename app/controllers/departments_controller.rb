class DepartmentsController < ApplicationController
  def index
    @departments = policy_scope(Department).left_joins(:employees)
                                           .select('departments.*, COUNT(employees.id) AS employees_count')
                                           .group('departments.id')
                                           .order(:name)
  end

  def new
    @department = Department.new
    authorize @department
  end

  def create
    @department = Department.new(department_params)
    authorize @department

    if @department.save
      redirect_to departments_path, notice: "Department was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def department_params
    params.require(:department).permit(:name)
  end
end

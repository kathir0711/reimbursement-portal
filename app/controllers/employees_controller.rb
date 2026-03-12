class EmployeesController < ApplicationController
  before_action :set_employee, only: [:edit, :update, :destroy]

  def index
    @employees        = policy_scope(Employee).includes(:department).order(:first_name)
    @pagy, @employees = pagy(@employees, items: 15)
  end

  def new
    @employee = Employee.new
    authorize @employee
    @departments = Department.order(:name)
  end

  def create
    @employee = Employee.new(employee_params)
    authorize @employee

    if @employee.save
      redirect_to employees_path, notice: "Employee was successfully created."
    else
      @departments = Department.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @employee
    @departments = Department.order(:name)
  end

  def update
    authorize @employee

    if @employee.update(employee_params)
      redirect_to employees_path, notice: "Employee was successfully updated."
    else
      @departments = Department.order(:name)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @employee

    if @employee.destroy
      redirect_to employees_path, notice: "Employee was successfully deleted."
    else
      redirect_to employees_path, alert: @employee.errors.full_messages.to_sentence
    end
  end

  private

  def set_employee
    @employee = Employee.find(params[:id])
  end

  def employee_params
    params.require(:employee).permit(:first_name, :last_name, :email, :designation, :department_id)
  end
end

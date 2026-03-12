class BillPolicy < ApplicationPolicy
  def index?
    true
  end

  def create?
    user.employee.present?
  end

  def new?
    create?
  end

  def edit?
    update?
  end

  def update?
    user.employee.present? && record.employee == user.employee && record.pending?
  end

  def approve?
    user.admin? && record.pending? && record.employee != user.employee
  end

  def reject?
    user.admin? && record.pending? && record.employee != user.employee
  end

  class Scope < Scope
    def resolve
      if user.admin?
        scope.all
      elsif user.employee.present?
        scope.where(employee: user.employee)
      else
        scope.none
      end
    end
  end
end

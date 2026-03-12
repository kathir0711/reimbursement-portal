class BillsController < ApplicationController
  before_action :set_bill, only: [:edit, :update, :approve, :reject]

  def index
    @bills        = policy_scope(Bill).includes(employee: :department).with_attached_attachments.order(created_at: :desc)
    @pagy, @bills = pagy(@bills, items: 15)

    scope            = policy_scope(Bill)
    @total_submitted = scope.sum(:amount)
    @total_approved  = scope.approved.sum(:amount)
  end

  def new
    unless current_user.employee.present?
      redirect_to bills_path, alert: "Your employee profile has not been set up yet. Please contact an admin."
      return
    end

    @bill = Bill.new
    authorize @bill
  end

  def create
    unless current_user.employee.present?
      redirect_to bills_path, alert: "Your employee profile has not been set up yet. Please contact an admin."
      return
    end

    @bill        = current_user.employee.bills.build(bill_params)
    @bill.status = :pending
    authorize @bill

    if @bill.save
      redirect_to bills_path, notice: "Bill was successfully submitted for review."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @bill
  end

  def update
    authorize @bill

    if @bill.update(bill_params)
      redirect_to bills_path, notice: "Bill was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  rescue ActiveRecord::StaleObjectError
    redirect_to bills_path, alert: "This bill was already updated by another user. Please refresh and try again."
  end

  def approve
    authorize @bill

    @bill.status      = :approved
    @bill.approved_by = current_user

    if @bill.save
      redirect_to bills_path, notice: "Bill has been approved."
    else
      redirect_to bills_path, alert: "Failed to approve bill: #{@bill.errors.full_messages.to_sentence}"
    end
  rescue ActiveRecord::StaleObjectError
    redirect_to bills_path, alert: "This bill was already updated by another user. Please refresh and try again."
  end

  def reject
    authorize @bill

    rejection_reason = params[:rejection_reason].presence
    unless rejection_reason
      redirect_to bills_path, alert: "Rejection reason is required."
      return
    end

    @bill.status           = :rejected
    @bill.approved_by      = current_user
    @bill.rejection_reason = rejection_reason

    if @bill.save
      redirect_to bills_path, notice: "Bill has been rejected."
    else
      redirect_to bills_path, alert: "Failed to reject bill: #{@bill.errors.full_messages.to_sentence}"
    end
  rescue ActiveRecord::StaleObjectError
    redirect_to bills_path, alert: "This bill was already updated by another user. Please refresh and try again."
  end

  private

  def set_bill
    @bill = Bill.find(params[:id])
  end

  def bill_params
    params.require(:bill).permit(:bill_type, :amount, :start_date, :end_date, :description, attachments: [])
  end
end

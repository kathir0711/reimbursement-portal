class Bill < ApplicationRecord
  belongs_to :employee
  belongs_to :approved_by, class_name: 'User', optional: true

  has_many_attached :attachments

  enum bill_type: { food: 0, travel: 1, others: 2 }
  enum status: { pending: 0, approved: 1, rejected: 2 }

  validates :amount, presence: true,
            numericality:      { greater_than: 0, less_than_or_equal_to: 1_000_000 }
  validates :bill_type, presence: true
  validates :status, presence: true
  validates :description, presence: true
  validates :start_date, presence: true
  # validates :end_date, presence: true
  validates :rejection_reason, presence: true, if: :rejected?

  # validate :end_date_after_start_date
  validate :status_transition_validity, on: :update
  validate :attachments_format

  private

  def end_date_after_start_date
    return if start_date.blank? || end_date.blank?

    if end_date < start_date
      errors.add(:end_date, 'must be on or after start date')
    end
  end

  def status_transition_validity
    return unless status_changed?

    if status_was != 'pending'
      errors.add(:status, 'can only be changed from pending')
    end
  end

  def attachments_format
    return unless attachments.attached?

    attachments.each do |attachment|
      unless attachment.content_type.in?(%w[image/jpeg image/png image/gif application/pdf])
        errors.add(:attachments, 'must be JPEG, PNG, GIF, or PDF files')
        break
      end

      if attachment.byte_size > 5.megabytes
        errors.add(:attachments, 'must be less than 5MB each')
        break
      end
    end
  end
end

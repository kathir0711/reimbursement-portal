module ApplicationHelper
  include Pagy::Frontend

  def status_badge(status)
    case status
    when 'approved'
      content_tag(:span, 'Approved', class: 'badge bg-success')
    when 'pending'
      content_tag(:span, 'Pending', class: 'badge bg-warning text-dark')
    when 'rejected'
      content_tag(:span, 'Rejected', class: 'badge bg-danger')
    else
      content_tag(:span, status.to_s.capitalize, class: 'badge bg-secondary')
    end
  end

  def bill_type_badge(bill_type)
    case bill_type
    when 'food'
      content_tag(:span, 'Food', class: 'badge bg-info text-dark')
    when 'travel'
      content_tag(:span, 'Travel', class: 'badge bg-primary')
    when 'others'
      content_tag(:span, 'Others', class: 'badge bg-secondary')
    else
      content_tag(:span, bill_type.to_s.capitalize, class: 'badge bg-secondary')
    end
  end

  def format_currency(amount)
    number_to_currency(amount, unit: "INR ", precision: 2, delimiter: ",")
  end
end

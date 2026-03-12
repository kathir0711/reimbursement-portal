puts "Seeding database..."

# Create Departments
departments = %w[Sales Engineering Marketing HR Finance].map do |name|
  Department.find_or_create_by!(name: name)
end
puts "Created #{departments.size} departments"

# Create Admin User
admin = User.find_or_create_by!(email: 'admin@example.com') do |u|
  u.name                  = 'Admin User'
  u.password              = 'password123'
  u.password_confirmation = 'password123'
  u.role                  = :admin
end
puts "Created admin: admin@example.com / password123"

# Create Employee record for Admin (so they can submit bills)
admin_employee = Employee.find_or_create_by!(email: 'admin@example.com') do |e|
  e.first_name  = 'Admin'
  e.last_name   = 'User'
  e.designation  = 'Administrator'
  e.department   = Department.find_by!(name: 'Finance')
  e.user         = admin
end
puts "Created employee record for admin"

# Create Second Admin (for cross-approval testing)
admin2 = User.find_or_create_by!(email: 'admin2@example.com') do |u|
  u.name                  = 'Admin Two'
  u.password              = 'password123'
  u.password_confirmation = 'password123'
  u.role                  = :admin
end

admin2_employee = Employee.find_or_create_by!(email: 'admin2@example.com') do |e|
  e.first_name  = 'Admin'
  e.last_name   = 'Two'
  e.designation  = 'Administrator'
  e.department   = Department.find_by!(name: 'HR')
  e.user         = admin2
end
puts "Created admin2: admin2@example.com / password123"

# Create Employee Users with Employee records
employee_data = [
  { first_name: 'John', last_name: 'Doe', email: 'john@example.com', designation: 'SDR', department: 'Sales' },
  { first_name: 'Andrew', last_name: 'Smith', email: 'andrew@example.com', designation: 'Intern', department: 'Engineering' },
  { first_name: 'Sarah', last_name: 'Johnson', email: 'sarah@example.com', designation: 'Manager', department: 'Marketing' }
]

employee_data.each do |data|
  user = User.find_or_create_by!(email: data[:email]) do |u|
    u.name                  = "#{data[:first_name]} #{data[:last_name]}"
    u.password              = 'password123'
    u.password_confirmation = 'password123'
    u.role                  = :employee
  end

  dept = Department.find_by!(name: data[:department])

  Employee.find_or_create_by!(email: data[:email]) do |e|
    e.first_name  = data[:first_name]
    e.last_name   = data[:last_name]
    e.designation = data[:designation]
    e.department  = dept
    e.user        = user
  end
end
puts "Created 3 employees: john@example.com, andrew@example.com, sarah@example.com (password: password123)"

# Create Sample Bills
john   = Employee.find_by!(email: 'john@example.com')
andrew = Employee.find_by!(email: 'andrew@example.com')

bills_data = [
  { employee: john, amount: 1000, bill_type: :food, status: :approved },
  { employee: john, amount: 2500, bill_type: :travel, status: :pending },
  { employee: andrew, amount: 1500, bill_type: :travel, status: :rejected, rejection_reason: 'Insufficient documentation' },
  { employee: john, amount: 500, bill_type: :others, status: :pending },
  { employee: andrew, amount: 800, bill_type: :food, status: :approved }
]

bills_data.each do |data|
  Bill.find_or_create_by!(
    employee:  data[:employee],
    amount:    data[:amount],
    bill_type: data[:bill_type]
  ) do |b|
    b.status           = data[:status]
    b.rejection_reason = data[:rejection_reason]
    b.approved_by      = admin if data[:status].in?([:approved, :rejected])
  end
end
puts "Created #{bills_data.size} sample bills"

# Create Admin-submitted bills (for testing cross-approval)
admin_bills_data = [
  { employee: admin_employee, amount: 3000, bill_type: :travel, status: :pending },
  { employee: admin_employee, amount: 750, bill_type: :food, status: :approved }
]

admin_bills_data.each do |data|
  Bill.find_or_create_by!(
    employee:  data[:employee],
    amount:    data[:amount],
    bill_type: data[:bill_type]
  ) do |b|
    b.status      = data[:status]
    b.approved_by = admin2 if data[:status] == :approved
  end
end
puts "Created #{admin_bills_data.size} admin-submitted bills"

puts "\nSeeding complete!"
puts "=" * 50
puts "Login credentials:"
puts "Admin:    admin@example.com / password123"
puts "Admin2:   admin2@example.com / password123"
puts "Employee: john@example.com / password123"
puts "Employee: andrew@example.com / password123"
puts "Employee: sarah@example.com / password123"
puts "=" * 50

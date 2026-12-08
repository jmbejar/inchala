desc "Crea o actualiza la cuenta con OWNER_EMAIL y OWNER_PASSWORD (si están definidas)"
task owner: :environment do
  email, password = ENV["OWNER_EMAIL"], ENV["OWNER_PASSWORD"]
  next puts("owner: OWNER_EMAIL/OWNER_PASSWORD no definidas, nada que hacer") if email.blank? || password.blank?

  User.find_or_initialize_by(email_address: email).update!(password:)
  puts "owner: cuenta lista (#{email})"
end

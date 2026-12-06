namespace :npm do
  desc "Audit npm packages for any known vulnerabilities"
  task :audit do
    unless system "npm audit --audit-level=moderate"
      exit 1
    end
  end
end

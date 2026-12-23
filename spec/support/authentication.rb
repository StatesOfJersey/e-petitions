require 'authlogic/test_case'

RSpec.configure do |config|
  mod = Module.new do
    def login_as(user)
      activate_authlogic
      AdminUserSession.create(user)
    end
  end

  config.include(mod, type: :controller)
  config.include(Authlogic::TestCase, type: :controller)
end

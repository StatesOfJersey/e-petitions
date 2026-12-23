Feature: Pete protects the website
  In order to be protect the site from exposure
  As Pete, the product owner
  I want to be able to control access to the website

  @allow-rescue
  Scenario: Taking the website down
    Given the site is disabled
    And I am on the home page
    Then I will see a 503 error page

  @allow-rescue
  Scenario: Password protecting the website
    Given the site is protected
    And the request is not local
    And I am on the home page
    Then I am asked for a username and password
    When I fill in the username and password
    And I press "Login"
    Then I should be on the home page
    And I should not see "Login to view the website"
    When I am on the logout page
    Then I am asked for a username and password

  @allow-rescue
  Scenario: Viewing a disabled website after logging in
    Given the site is disabled
    And the site is protected
    And the request is not local
    And I am on the login page
    When I fill in the username and password
    And I press "Login"
    Then I should be on the home page
    And I should not see "Login to view the website"

# Rails Foundation Template
# Usage: rails new myapp -d postgresql --template=foundation.rb

def source_paths
  [__dir__]
end

# Add gems to Gemfile
gem_group :development, :test do
  gem 'rspec-rails', '~> 7.0'
  gem 'factory_bot_rails'
  gem 'faker'
  gem 'debug', platforms: %i[mri windows], require: 'debug/prelude'
  gem 'brakeman', require: false
  gem 'rubocop-rails-omakase', require: false
end

gem_group :development do
  gem 'web-console'
  gem 'letter_opener'
  gem 'letter_opener_web'
end

gem_group :test do
  gem 'shoulda-matchers', '~> 6.0'
  gem 'capybara'
  gem 'selenium-webdriver'
end

# Authentication
gem 'devise', '~> 4.9'

# Frontend
gem 'tailwindcss-rails', '~> 3.4'

# Background jobs and email
gem 'solid_queue', '~> 1.0'

after_bundle do
  # Install Tailwind CSS
  rails_command 'tailwindcss:install'

  # Install Devise
  generate 'devise:install'

  # Generate User model with Devise
  generate :devise, 'User', 'first_name:string', 'last_name:string'

  # Add full_name method to User model
  inject_into_file 'app/models/user.rb', after: "class User < ApplicationRecord\n" do <<-RUBY
  # Devise modules
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # User name
  def full_name
    "\#{first_name} \#{last_name}".strip
  end
RUBY
  end

  # Configure Solid Queue for Active Job
  gsub_file 'config/environments/development.rb',
    /config\.active_job\.queue_adapter\s*=.*$/,
    'config.active_job.queue_adapter = :solid_queue'

  gsub_file 'config/environments/production.rb',
    /config\.active_job\.queue_adapter\s*=.*$/,
    'config.active_job.queue_adapter = :solid_queue'

  # Configure Action Mailer to use Solid Queue
  inject_into_file 'config/environments/development.rb', after: "config.action_mailer.raise_delivery_errors = false\n" do <<-RUBY

  # Configure Action Mailer for Solid Queue
  config.action_mailer.delivery_method = :smtp
  config.action_mailer.perform_deliveries = true
  config.action_mailer.deliver_later_queue_name = :default
  config.action_mailer.default_url_options = { host: 'localhost', port: 3000 }

  # Letter Opener for development emails
  config.action_mailer.delivery_method = :letter_opener
  config.action_mailer.perform_deliveries = true
RUBY
  end

  inject_into_file 'config/environments/production.rb', after: "# config.action_mailer.raise_delivery_errors = false\n" do <<-RUBY

  # Configure Action Mailer for production
  config.action_mailer.delivery_method = :smtp
  config.action_mailer.perform_deliveries = true
  config.action_mailer.deliver_later_queue_name = :default
  config.action_mailer.default_url_options = { host: ENV['APP_HOST'] }

  config.action_mailer.smtp_settings = {
    address: ENV['SMTP_ADDRESS'],
    port: ENV.fetch('SMTP_PORT', 587).to_i,
    domain: ENV['SMTP_DOMAIN'],
    user_name: ENV['SMTP_USERNAME'],
    password: ENV['SMTP_PASSWORD'],
    authentication: :plain,
    enable_starttls_auto: true
  }
RUBY
  end

  # Update database.yml for Solid Queue
  append_to_file 'config/database.yml' do <<-YAML

# Solid Queue database configuration
queue:
  <<: *default
  database: <%= ENV.fetch("DB_NAME", "#{app_name}") %>_queue
  migrations_paths: db/queue_migrate
YAML
  end

  # Install Solid Queue
  rails_command 'solid_queue:install'

  # Install RSpec
  generate 'rspec:install'

  # Configure RSpec
  inject_into_file 'spec/rails_helper.rb', after: "RSpec.configure do |config|\n" do <<-RUBY
  # FactoryBot
  config.include FactoryBot::Syntax::Methods

  # Devise helpers for request specs
  config.include Devise::Test::IntegrationHelpers, type: :request
  config.include Devise::Test::ControllerHelpers, type: :controller
RUBY
  end

  # Add Shoulda Matchers configuration
  create_file 'spec/support/shoulda_matchers.rb' do <<-RUBY
require 'shoulda/matchers'

Shoulda::Matchers.configure do |config|
  config.integrate do |with|
    with.test_framework :rspec
    with.library :rails
  end
end
RUBY
  end

  # Uncomment spec/support loading
  gsub_file 'spec/rails_helper.rb',
    /# Dir\[Rails\.root\.join\('spec', 'support'/,
    "Dir[Rails.root.join('spec', 'support'"

  # Create User factory
  create_file 'spec/factories/users.rb' do <<-RUBY
FactoryBot.define do
  factory :user do
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    email { Faker::Internet.email }
    password { 'password123' }
    password_confirmation { 'password123' }
  end
end
RUBY
  end

  # Create User model spec
  create_file 'spec/models/user_spec.rb' do <<-RUBY
require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:email) }
  end

  describe '#full_name' do
    it 'returns the full name' do
      user = build(:user, first_name: 'John', last_name: 'Doe')
      expect(user.full_name).to eq('John Doe')
    end

    it 'handles missing names gracefully' do
      user = build(:user, first_name: '', last_name: '')
      expect(user.full_name).to eq('')
    end
  end
end
RUBY
  end

  # Create Procfile.dev
  create_file 'Procfile.dev' do <<-PROCFILE
web: bin/rails server -p 3000
css: bin/rails tailwindcss:watch
queue: bin/rails solid_queue:start
PROCFILE
  end

  # Create Makefile
  create_file 'Makefile' do <<-MAKE
.PHONY: help install setup run test db.migrate db.reset db.seed lint lint.fix console

help:
\t@echo "Available commands:"
\t@echo "  make install      - Install dependencies"
\t@echo "  make setup        - Full setup (install, create DB, migrate, seed)"
\t@echo "  make run          - Start web server, CSS watcher, and queue worker"
\t@echo "  make test         - Run RSpec test suite"
\t@echo "  make db.migrate   - Run database migrations"
\t@echo "  make db.reset     - Drop, create, migrate, and seed database"
\t@echo "  make db.seed      - Seed database"
\t@echo "  make lint         - Run Rubocop linter"
\t@echo "  make lint.fix     - Run Rubocop with auto-fix"
\t@echo "  make console      - Open Rails console"

install:
\tbundle install

setup: install
\tbin/rails db:create db:migrate db:seed

run:
\tbin/dev

test:
\tbundle exec rspec

db.migrate:
\tbin/rails db:migrate

db.reset:
\tbin/rails db:drop db:create db:migrate db:seed

db.seed:
\tbin/rails db:seed

lint:
\tbundle exec rubocop

lint.fix:
\tbundle exec rubocop -A

console:
\tbin/rails console
MAKE
  end

  # Create .env.example
  create_file '.env.example' do <<-ENV
# Database
DB_NAME=#{app_name}
DB_USERNAME=postgres
DB_PASSWORD=

# Email (Production)
APP_HOST=example.com
SMTP_ADDRESS=smtp.example.com
SMTP_PORT=587
SMTP_DOMAIN=example.com
SMTP_USERNAME=
SMTP_PASSWORD=
ENV
  end

  # Add Letter Opener Web routes
  route "mount LetterOpenerWeb::Engine, at: '/letter_opener' if Rails.env.development?"

  # Set root route
  route "root 'home#index'"

  # Create a simple home controller
  generate :controller, 'home', 'index', '--no-helper', '--no-assets'

  # Update home view
  create_file 'app/views/home/index.html.erb', force: true do <<-HTML
<div class="min-h-screen bg-gray-50 flex items-center justify-center">
  <div class="max-w-md w-full space-y-8 p-8">
    <div class="text-center">
      <h1 class="text-4xl font-bold text-gray-900 mb-2">Rails Foundation</h1>
      <p class="text-gray-600 mb-8">Your app is ready to build!</p>

      <div class="space-y-4">
        <% if user_signed_in? %>
          <div class="bg-white p-6 rounded-lg shadow">
            <p class="text-sm text-gray-600 mb-2">Signed in as:</p>
            <p class="font-semibold text-lg"><%= current_user.full_name %></p>
            <p class="text-gray-500 text-sm"><%= current_user.email %></p>
            <%= button_to "Sign Out", destroy_user_session_path, method: :delete,
                class: "mt-4 w-full bg-red-500 text-white px-4 py-2 rounded hover:bg-red-600" %>
          </div>
        <% else %>
          <div class="space-x-4">
            <%= link_to "Sign In", new_user_session_path,
                class: "inline-block bg-blue-500 text-white px-6 py-2 rounded hover:bg-blue-600" %>
            <%= link_to "Sign Up", new_user_registration_path,
                class: "inline-block bg-green-500 text-white px-6 py-2 rounded hover:bg-green-600" %>
          </div>
        <% end %>
      </div>
    </div>
  </div>
</div>
HTML
  end

  # Run migrations
  rails_command 'db:create'
  rails_command 'db:migrate'

  # Initialize git
  git :init
  git add: '.'
  git commit: "-m '🎉 Initial commit with Rails Foundation template'"

  say
  say "✅ Rails Foundation setup complete!", :green
  say
  say "Next steps:", :yellow
  say "  1. cd #{app_name}"
  say "  2. Copy .env.example to .env and configure if needed"
  say "  3. Run 'make run' or 'bin/dev' to start the server"
  say "  4. Visit http://localhost:3000"
  say
  say "Development email preview: http://localhost:3000/letter_opener", :cyan
  say
end

# Rails Foundation

> A modern Rails 8 application template with authentication, background jobs, email delivery, and testing—ready in 60 seconds.

## Why Rails Foundation?

Stop spending hours configuring the same stack for every new Rails project. Rails Foundation gives you a production-ready starting point with sensible defaults and modern best practices.

**Zero to running app in one command:**
```bash
rails new myapp -d postgresql --template=foundation.rb && cd myapp && make run
```

## Features

### 🔐 Authentication Ready
- **Devise** pre-configured with a complete User model
- Fields: `first_name`, `last_name`, `email`, plus helpful `full_name` method
- Sign up, sign in, password reset, and email confirmation flows
- Beautiful Tailwind-styled auth pages

### 📧 Email Built-In
- **Development**: Emails open automatically in your browser (Letter Opener)
- **Production**: SMTP ready with environment variables
- **Delivery**: Async sending via Solid Queue background jobs
- Zero configuration needed to start sending emails

### ⚡ Modern Frontend
- **Tailwind CSS v4** - Utility-first styling
- **Hotwire** (Turbo + Stimulus) - SPA-like experience without complexity
- **Import maps** - Zero build step, just write modern JavaScript
- **Propshaft** - Fast, modern asset pipeline

### 🚀 Background Jobs
- **Solid Queue** - Database-backed job processing (no Redis needed)
- Emails automatically sent in background
- Procfile includes queue worker for development
- Production-ready out of the box

### 🧪 Testing Suite
- **RSpec** - Modern testing framework
- **FactoryBot** - Clean test data creation
- **Faker** - Realistic fake data
- **Shoulda Matchers** - Readable Rails assertions
- **Capybara** - Integration testing
- Pre-built User factory and specs

### 🛠️ Developer Experience
- **Makefile** - Common commands at your fingertips (`make run`, `make test`)
- **Procfile.dev** - Run web server, CSS watcher, and queue worker together
- **Rubocop Rails Omakase** - DHH-approved linting
- **Brakeman** - Security vulnerability scanning
- **Letter Opener Web** - Email debugging interface

### 🐳 Deployment Ready
- **Kamal** configuration included
- Multi-database setup (primary + queue)
- Environment-based configuration
- Docker-ready

## Quick Start

### Option 1: Direct from URL (Recommended)

```bash
# Create new app with template
rails new myapp -d postgresql --template=https://raw.githubusercontent.com/YOUR_USERNAME/rails-foundation/main/foundation.rb

# Start developing
cd myapp
make run

# Visit http://localhost:3000
```

### Option 2: Local Template

```bash
# Clone the template
git clone https://github.com/YOUR_USERNAME/rails-foundation.git

# Use it
rails new myapp -d postgresql --template=rails-foundation/foundation.rb

# Start developing
cd myapp
make run
```

### What Happens During Setup?

The template automatically:
1. ✅ Installs all gems (Devise, Tailwind, RSpec, etc.)
2. ✅ Configures PostgreSQL with multi-database support
3. ✅ Sets up Devise with User model and auth views
4. ✅ Installs Tailwind CSS with watch mode
5. ✅ Configures Solid Queue for jobs and emails
6. ✅ Sets up RSpec with FactoryBot and test helpers
7. ✅ Creates Makefile and Procfile.dev
8. ✅ Creates `.env.example` for configuration
9. ✅ Builds a simple homepage with auth links
10. ✅ Runs database migrations
11. ✅ Initializes git with initial commit

**Total time: ~60 seconds**

## Usage Guide

### Development Commands

The Makefile gives you easy access to common tasks:

```bash
make run          # Start everything (web + CSS + queue)
make test         # Run full test suite
make console      # Rails console
make db.migrate   # Run migrations
make db.reset     # Fresh database with seeds
make lint         # Check code style
make lint.fix     # Auto-fix style issues
```

### Running the App

Start all processes at once:
```bash
make run
# or
bin/dev
```

This runs three processes:
- **Web server** - Rails on `localhost:3000`
- **CSS watcher** - Auto-compiles Tailwind on file changes
- **Queue worker** - Processes background jobs (including emails)

### Viewing Emails in Development

All emails automatically open in your browser thanks to Letter Opener.

View email archive: **http://localhost:3000/letter_opener**

### Environment Configuration

Copy the example file and customize:
```bash
cp .env.example .env
```

Required for production:
```bash
# Email
APP_HOST=yourapp.com
SMTP_ADDRESS=smtp.example.com
SMTP_PORT=587
SMTP_DOMAIN=yourapp.com
SMTP_USERNAME=your_username
SMTP_PASSWORD=your_password

# Database (optional)
DB_NAME=myapp
DB_USERNAME=postgres
DB_PASSWORD=
```

## What You Get

### User Model

```ruby
# Pre-configured with Devise
class User < ApplicationRecord
  # Devise modules already set up
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Helper method included
  def full_name
    "#{first_name} #{last_name}".strip
  end
end

# In your code:
user = User.create!(
  first_name: "Jane",
  last_name: "Doe",
  email: "jane@example.com",
  password: "password123"
)

user.full_name  # => "Jane Doe"
```

### Testing Helpers

```ruby
# spec/factories/users.rb - Already created
FactoryBot.define do
  factory :user do
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    email { Faker::Internet.email }
    password { 'password123' }
  end
end

# Use in your specs:
user = create(:user)
expect(user.full_name).to eq("#{user.first_name} #{user.last_name}")
```

### Homepage

A simple, clean homepage that shows:
- **Logged out**: Sign In and Sign Up buttons
- **Logged in**: User's full name, email, and Sign Out button

All styled with Tailwind and ready to customize.

## Database Setup

Two PostgreSQL databases are configured:

1. **Primary** - `myapp_development` / `myapp_production`
   - Your application data
   - User accounts, etc.

2. **Queue** - `myapp_queue`
   - Solid Queue background jobs
   - Email delivery queue
   - Separate for performance

## Project Structure

```
myapp/
├── app/
│   ├── models/
│   │   └── user.rb                    # Devise User with name fields
│   ├── controllers/
│   │   └── home_controller.rb         # Simple homepage
│   ├── views/
│   │   ├── home/index.html.erb        # Homepage with auth
│   │   └── devise/                    # Auth views
│   └── javascript/
│       └── controllers/               # Stimulus controllers
├── spec/
│   ├── factories/users.rb             # User test factory
│   ├── models/user_spec.rb            # User tests
│   └── support/
│       └── shoulda_matchers.rb        # Test helpers
├── config/
│   ├── database.yml                   # Multi-db config
│   ├── tailwind.config.js             # Tailwind settings
│   └── importmap.rb                   # JS dependencies
├── Procfile.dev                       # Dev processes
├── Makefile                           # Common commands
└── .env.example                       # Config template
```

## Next Steps

Rails Foundation gives you a rock-solid base. Here's what to build next:

### 1. Add Your Domain Models
```bash
rails g model Post title:string body:text user:references
rails db:migrate
```

### 2. Customize Authentication
```bash
# Generate editable Devise views
rails g devise:views

# Edit app/views/devise/* to match your design
```

### 3. Add Authorization
```bash
# Add Pundit for authorization
bundle add pundit
rails g pundit:install
```

### 4. Build an Admin Interface
```bash
# Generate admin namespace
rails g controller Admin::Dashboard index
```

### 5. Add File Uploads
```bash
# Active Storage is already installed
rails active_storage:install
rails db:migrate

# In your model:
has_one_attached :avatar
```

### 6. Add API Support
```bash
# Add JSON API gems
bundle add jsonapi-serializer
bundle add jwt

# Create API namespace
rails g controller Api::V1::Posts index show create update destroy
```

## Frequently Asked Questions

**Q: Can I customize the User model fields?**
A: Yes! After creation, just generate a migration to add/remove fields.

**Q: Do I need Redis for background jobs?**
A: No! Solid Queue uses PostgreSQL, so one less dependency.

**Q: Can I use MySQL instead of PostgreSQL?**
A: Yes, but you'll need to change the `-d postgresql` flag and update database.yml.

**Q: How do I send emails in my app?**
A: Just use standard Rails mailers. They'll automatically send via Solid Queue:
```ruby
UserMailer.welcome_email(@user).deliver_later
```

**Q: Can I use this for API-only apps?**
A: It's optimized for full-stack apps, but you can remove Tailwind/views for API-only.

**Q: Is this production-ready?**
A: Yes! All components (Devise, Solid Queue, PostgreSQL) are battle-tested in production.

## Contributing

Found a bug? Have an idea? Contributions are welcome!

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing`)
5. Open a Pull Request

## Philosophy

Rails Foundation follows these principles:

- **Modern but stable** - Rails 8 + proven gems, not experimental tech
- **Batteries included** - Everything you need, nothing you don't
- **Zero config to start** - Works immediately, customize later
- **Production-ready** - Not just for prototypes
- **Developer happiness** - Great DX with helpful tooling

## Credits

Built with love by developers who were tired of configuring the same stack over and over.

Powered by:
- [Ruby on Rails](https://rubyonrails.org/)
- [Devise](https://github.com/heartcombo/devise)
- [Tailwind CSS](https://tailwindcss.com/)
- [Hotwire](https://hotwired.dev/)
- [RSpec](https://rspec.info/)
- [Solid Queue](https://github.com/basecamp/solid_queue)

## License

MIT - Use it for whatever you want!

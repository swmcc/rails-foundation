# Rails Foundation 🏗️

A Rails 8 application template that sets up a modern, production-ready foundation for your projects.

## What's Included

### Core Stack
- **Rails 8.x** with Ruby 3.3+
- **PostgreSQL** database
- **Devise** authentication with User model
- **Solid Queue** for background jobs and email delivery
- **Tailwind CSS v4** for styling
- **Hotwire** (Turbo + Stimulus) for interactivity
- **Propshaft** asset pipeline
- **Import maps** for JavaScript (no build step)

### User Model
Pre-configured User model with:
- `first_name` (string)
- `last_name` (string)
- `email` (string, via Devise)
- `full_name` method returning combined name
- Devise authentication (database_authenticatable, registerable, recoverable, rememberable, validatable)

### Email Configuration
- **Development**: Letter Opener (view emails in browser at `/letter_opener`)
- **Production**: SMTP configuration via environment variables
- **Delivery**: Async via Solid Queue background jobs

### Testing
- **RSpec** test framework
- **FactoryBot** for test data
- **Faker** for realistic fake data
- **Shoulda Matchers** for Rails validations/associations
- **Capybara** for integration testing
- Pre-configured User factory and model spec

### Development Tools
- **Brakeman** security scanner
- **Rubocop Rails Omakase** linting
- **Makefile** with common commands
- **Procfile.dev** for running web, CSS, and queue processes
- **Letter Opener Web** for email preview

### Deployment
- **Kamal**-ready for Docker deployment
- Environment variable configuration
- Multi-database setup (primary, queue)

## Usage

### Create a New App

```bash
rails new myapp -d postgresql --template=https://raw.githubusercontent.com/YOUR_USERNAME/rails-foundation/main/foundation.rb
```

Or clone this repo and use locally:

```bash
git clone https://github.com/YOUR_USERNAME/rails-foundation.git
rails new myapp -d postgresql --template=rails-foundation/foundation.rb
```

### After Creation

1. Navigate to your app:
   ```bash
   cd myapp
   ```

2. Copy environment variables:
   ```bash
   cp .env.example .env
   ```

3. Start the server (runs web, CSS watcher, and Solid Queue):
   ```bash
   make run
   # or
   bin/dev
   ```

4. Visit your app:
   ```
   http://localhost:3000
   ```

5. View development emails:
   ```
   http://localhost:3000/letter_opener
   ```

## Makefile Commands

```bash
make help         # Show all available commands
make install      # Install dependencies
make setup        # Full setup (install, create DB, migrate, seed)
make run          # Start web server, CSS watcher, and queue worker
make test         # Run RSpec test suite
make db.migrate   # Run database migrations
make db.reset     # Drop, create, migrate, and seed database
make db.seed      # Seed database
make lint         # Run Rubocop linter
make lint.fix     # Run Rubocop with auto-fix
make console      # Open Rails console
```

## Procfile.dev

The template includes a `Procfile.dev` that runs three processes:

```
web: bin/rails server -p 3000        # Rails server
css: bin/rails tailwindcss:watch     # Tailwind CSS watcher
queue: bin/rails solid_queue:start   # Background job processor
```

Start all processes with `bin/dev` or `make run`.

## Database Configuration

The template configures two databases:

1. **Primary database**: `myapp_development` / `myapp_production`
2. **Queue database**: `myapp_queue` (for Solid Queue)

### Environment Variables

Copy `.env.example` to `.env` and configure:

```bash
# Database
DB_NAME=myapp
DB_USERNAME=postgres
DB_PASSWORD=

# Email (Production)
APP_HOST=example.com
SMTP_ADDRESS=smtp.example.com
SMTP_PORT=587
SMTP_DOMAIN=example.com
SMTP_USERNAME=
SMTP_PASSWORD=
```

## Email Configuration

### Development
Emails are automatically opened in your browser via Letter Opener.

View all emails at: `http://localhost:3000/letter_opener`

### Production
Configure SMTP settings via environment variables (see `.env.example`).

All emails are sent asynchronously via Solid Queue background jobs.

## Testing

Run the full test suite:
```bash
make test
# or
bundle exec rspec
```

### Example User Spec

```ruby
user = create(:user, first_name: 'Jane', last_name: 'Doe')
expect(user.full_name).to eq('Jane Doe')
expect(user.email).to be_present
```

## Project Structure

```
myapp/
├── app/
│   ├── models/
│   │   └── user.rb              # Devise User with first_name, last_name
│   ├── controllers/
│   │   └── home_controller.rb   # Simple homepage
│   └── views/
│       └── home/
│           └── index.html.erb    # Homepage with auth links
├── spec/
│   ├── factories/
│   │   └── users.rb              # User factory
│   ├── models/
│   │   └── user_spec.rb          # User model tests
│   └── support/
│       └── shoulda_matchers.rb   # Shoulda Matchers config
├── config/
│   └── database.yml              # Multi-database config
├── Procfile.dev                  # Development processes
├── Makefile                      # Development commands
└── .env.example                  # Environment variables template
```

## What's Next?

This foundation gives you a solid starting point. From here you can:

1. **Add your models**: Generate resources with `rails g scaffold Post title:string body:text user:references`
2. **Customize Devise views**: `rails g devise:views`
3. **Add authorization**: Consider Pundit or CanCanCan
4. **Add admin interface**: Administrate, ActiveAdmin, or custom admin namespace
5. **Configure Active Storage**: For file uploads (images, documents, etc.)
6. **Add API support**: JSON:API serializers, JWT authentication
7. **Customize Tailwind**: Edit `config/tailwind.config.js`

## Contributing

Found a bug or have a suggestion? Open an issue or submit a pull request!

## License

MIT

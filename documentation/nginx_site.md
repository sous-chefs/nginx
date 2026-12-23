# nginx_site

[Back to resource list](../README.md#resources)

## Actions

- `:create` - Create an nginx site configuration file
- `:delete` - Delete an nginx site configuration file
- `:enable` - Enable a pre-existing configuration file
- `:disable` - Disable a pre-existing configuration file

Site names accept an optional `.conf` suffix. The filename `list.conf` is
reserved for the generated include list. Deletion removes both the active
file and any disabled copy.

## Properties

| Name               | Type          | Default                  | Description                                               |
|--------------------|---------------|--------------------------|-----------------------------------------------------------|
| `conf_dir`         | String        | `/etc/nginx/conf.http.d` | Directory to create configuration file in                 |
| `cookbook`         | String        | `nginx`                  | Cookbook to source configuration file template from       |
| `template`         | String        | `site-template.erb`      | Template to use to generate the configuration file        |
| `owner`            | String        | `root`                   | Nginx configuration file/folder owner.                    |
| `group`            | String        | `root`                   | Nginx configuration file/folder group.                    |
| `mode`             | String        | `0640`                   | Nginx configuration file mode.                            |
| `folder_mode`      | String        | `0750`                   | Nginx configuration folder mode.                          |
| `variables`        | Hash          | `{}`                     | Additional variables to include in site template          |
| `template_helpers` | String, Array | `nil`                    | Additional helper modules to include in the site template |

## Usage

### Example

#### Using the default template

```ruby
nginx_site 'test_site' do
  mode '0644'

  variables(
    'server' => {
      'listen' => [ '*:80' ],
      'server_name' => [ 'test_site' ],
      'access_log' => '/var/log/nginx/test_site.access.log',
      'locations' => {
        '/' => {
          'root' => '/var/www/nginx-default',
          'index' => 'index.html index.htm',
        },
      },
    }
  )

  action :create
  notifies :reload, 'nginx_service[nginx]', :delayed
end
```

#### Overriden template and disabled

```ruby
nginx_site 'test_site_disabled' do
  template 'default-site.erb'

  variables(
    'port': 80,
    'server_name': 'test_site',
    'default_root': '/var/www/nginx-default',
    'nginx_log_dir': '/var/log/nginx'
  )
  action [:create, :disable]
  notifies :reload, 'nginx_service[nginx]', :delayed
end
```

## Multiple servers and log destinations

The default template accepts either one server hash or an array of servers.
A scalar server name works like a single-item array for default log paths.
Set `access_log` to false to disable request logging. Both log directives
accept arrays for multiple destinations. HTTP options can repeat through
arrays. Use nil for a standalone map directive such as `hostnames`.

```ruby
nginx_site 'pair.conf' do
  variables(
    'server' => [
      { 'listen' => '80', 'server_name' => 'app.example.org', 'access_log' => false },
      { 'listen' => '8080', 'server_name' => 'api.example.org', 'access_log' => ['/var/log/api', '/var/log/extra combined'] },
    ],
    'map' => { '$host $region' => { 'hostnames' => nil, 'default' => 'eu' } },
    'options' => { 'add_header' => ['X-One 1', 'X-Two 2'] }
  )
end
```

## Create a disabled site

Use `action [:create, :disable]` to render the disabled configuration directly
and remove an existing active copy. Repeated runs leave an unchanged disabled
site in place without triggering reload notifications. Use `:enable` to
activate the saved configuration.

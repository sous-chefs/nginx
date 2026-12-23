require 'spec_helper'

describe 'nginx_site' do
  step_into :nginx_site, :nginx_install
  platform  'ubuntu'

  before do
    stub_command('/usr/sbin/nginx -t').and_return(true)
  end

  context 'with default properties' do
    recipe do
      nginx_install 'distro'
      nginx_site    'default'
    end
  end

  context 'with template' do
    recipe do
      nginx_install 'distro'

      nginx_site 'default' do
        template 'default-site.erb'
      end

      nginx_site 'disabled' do
        template 'default-site.erb'
        action [:create, :disable]
      end
    end

    it { is_expected.to create_template('/etc/nginx/conf.http.d/default.conf').with_source('default-site.erb') }
    it { is_expected.to delete_file('/etc/nginx/conf.http.d/disabled.conf') }
    it { is_expected.to create_template('/etc/nginx/conf.http.d/disabled.conf.disabled').with_source('default-site.erb') }
    it { is_expected.to nothing_ruby_block('Disable site disabled') }
    it { is_expected.to create_template('/etc/nginx/conf.http.d/list.conf').with_source('list.conf.erb') }
  end

  context 'delete site' do
    recipe do
      nginx_install 'distro'

      nginx_site 'default' do
        action :delete
      end
    end

    it { is_expected.to delete_file('/etc/nginx/conf.http.d/default.conf') }
  end

  context 'with a configuration suffix' do
    recipe do
      nginx_site 'example.conf' do
        action [:create, :delete]
      end
    end

    it { is_expected.to create_template('/etc/nginx/conf.http.d/example.conf') }
    it { is_expected.to delete_file('/etc/nginx/conf.http.d/example.conf') }
    it { is_expected.to delete_file('/etc/nginx/conf.http.d/example.conf.disabled') }
  end

  context 'with the reserved include list name' do
    recipe do
      nginx_site 'list'
    end

    it { expect { chef_run }.to raise_error(ArgumentError, /reserved/) }
  end

  context 'multiple server blocks and repeated directives' do
    recipe do
      nginx_site 'pair' do
        variables(
          'server' => [
            { 'listen' => '80', 'server_name' => 'app.example.org', 'access_log' => false },
            { 'listen' => '8080', 'server_name' => ['api.example.org'], 'access_log' => ['/var/log/api', '/var/log/extra combined'] },
          ],
          'map' => { '$host $region' => { 'hostnames' => nil, 'default' => 'eu' } },
          'options' => { 'add_header' => ['X-One 1', 'X-Two 2'] }
        )
      end
    end

    let(:site) { '/etc/nginx/conf.http.d/pair.conf' }
    it { is_expected.to render_file(site).with_content(/server_name app.example.org;.*server_name api.example.org;/m) }
    it { is_expected.to render_file(site).with_content('site-app.example.org-error.log;') }
    it { is_expected.to render_file(site).with_content('access_log off;') }
    it { is_expected.to render_file(site).with_content(%r{access_log /var/log/api;.*access_log /var/log/extra combined;}m) }
    it { is_expected.to render_file(site).with_content(/hostnames;.*default eu;/m) }
    it { is_expected.to render_file(site).with_content(/add_header X-One 1;.*add_header X-Two 2;/m) }
  end
end

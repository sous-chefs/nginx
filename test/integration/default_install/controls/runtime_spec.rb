control 'nginx-runtime-settings' do
  title 'Worker and HTTP settings are active and disabled sites stay out of the include list'

  describe file('/etc/nginx/nginx.conf') do
    its('content') { should include 'worker_rlimit_nofile 8192;' }
    its('content') { should include 'multi_accept on;' }
    its('content') { should include 'keepalive_requests 100;' }
    its('content') { should include 'server_tokens off;' }
  end

  describe command('nginx -t') do
    its('exit_status') { should eq 0 }
  end

  describe file('/etc/nginx/conf.http.d/test_site_disabled.conf.disabled') do
    it { should be_file }
  end

  describe file('/etc/nginx/conf.http.d/test_site_disabled.conf') do
    it { should_not exist }
  end

  describe file('/etc/nginx/conf.http.d/list.conf') do
    its('content') { should_not include 'test_site_disabled' }
  end
end

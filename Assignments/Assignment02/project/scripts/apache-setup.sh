#!/usr/bin/env bash
set -euo pipefail

server_name='${server_name}'
server_role='${server_role}'
imds=http://169.254.169.254

dnf upgrade -y
dnf install -y httpd
hostnamectl set-hostname "$server_name"

token=$(curl -fsS --retry 4 --max-time 5 -X PUT "$imds/latest/api/token" \
  -H 'X-aws-ec2-metadata-token-ttl-seconds: 300')

metadata() {
  curl -fsS --max-time 5 \
    -H "X-aws-ec2-metadata-token: $token" \
    "$imds/latest/meta-data/$1"
}

private_ip=$(metadata local-ipv4)
public_ip=$(metadata public-ipv4)
public_dns=$(metadata public-hostname || printf 'Unavailable')
instance_id=$(metadata instance-id)

cat > /var/www/html/index.html <<HTML
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Assignment 02 Backend</title>
<style>
body {
    font-family: Arial, sans-serif;
    background: #eff6ff;
    color: #172554;
    margin: 3rem;
}
.container {
    background: white;
    padding: 30px;
    border-radius: 12px;
    border-left: 6px solid #2563eb;
    max-width: 750px;
}
</style>
</head>
<body>
<div class="container">
<h1>Backend: $server_name</h1>
<p>Role: $server_role</p>
<p>Hostname: $(hostname)</p>
<p>Instance ID: $instance_id</p>
<p>Private IP: $private_ip</p>
<p>Public IP: $public_ip</p>
<p>Public DNS: $public_dns</p>
<p>Deployed: $(date -u '+%Y-%m-%d %H:%M:%S UTC')</p>
<p>Status: Active and running</p>
</div>
</body>
</html>
HTML

chmod 0644 /var/www/html/index.html
systemctl enable --now httpd

#!/bin/bash
# Run on the server ONCE, after your domain points to the server's IP.
# Usage: sudo ./enable-https.sh app.example.com you@example.com
set -euo pipefail

DOMAIN="${1:?Usage: sudo $0 <domain> <email>}"
EMAIL="${2:?Usage: sudo $0 <domain> <email>}"

# Install the Nginx config with your domain filled in
sed "s/DOMAIN_NAME/${DOMAIN}/" /opt/app/nginx/app.conf > /etc/nginx/sites-available/app
ln -sf /etc/nginx/sites-available/app /etc/nginx/sites-enabled/app
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl reload nginx

# Free SSL certificate from Let's Encrypt; Certbot also sets up auto-renewal
certbot --nginx -d "$DOMAIN" -m "$EMAIL" --agree-tos --non-interactive --redirect

echo "Done: https://${DOMAIN}"

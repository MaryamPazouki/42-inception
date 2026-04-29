#!/bin/bash
set -e

if [ ! -f /var/www/html/wp-config.php ]; then
    # Create wp-config.php
    cp wp-config-sample.php wp-config.php
    sed -i "s/database_name_here/${MYSQL_DATABASE}/" wp-config.php
    sed -i "s/username_here/${MYSQL_USER}/" wp-config.php
    sed -i "s/password_here/$(cat /run/secrets/db_user_password)/" wp-config.php
    sed -i "s/localhost/mariadb/" wp-config.php
    
    # Wait for MariaDB to be ready
    echo "Waiting for MariaDB to be ready..."
    until mysqladmin ping -h"mariadb" -u"${MYSQL_USER}" -p"$(cat /run/secrets/db_user_password)" --silent; do
        echo 'MariaDB is unavailable - sleeping'
        sleep 2
    done
    echo "MariaDB is ready!"
    
    # Install WordPress database tables
    wp core install --url="${DOMAIN_NAME}" \
        --title="WordPress" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --allow-root
    
    # Create additional user if provided
    if [ -n "${WP_USER}" ]; then
        wp user create "${WP_USER}" "${WP_USER_EMAIL}" \
            --user_pass="${WP_USER_PASSWORD}" \
            --allow-root
    fi
fi

exec "$@"

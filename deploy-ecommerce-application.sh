#!/bin/bash

# install and configure the firewall service
echo "================install and configure the firewall service=================="
echo
sudo yum install -y firewalld
sudo systemctl start firewalld
sudo systemctl enable firewalld
sudo systemctl status firewalld
echo "============================================================================"
echo

# install and configure the mariaDB service
echo "================Install MariaDB============================================="
echo
sudo yum install -y mariadb-server
sudo systemctl start mariadb
sudo systemctl enable mariadb
echo "============================================================================"
echo

# Configure firewall for Database
echo "================Configure firewall for Database============================="
echo
sudo firewall-cmd --permanent --zone=public --add-port=3306/tcp
sudo firewall-cmd --reload
echo "============================================================================"
echo

# Configure Database
echo "================Configure Database==========================================="
echo
cat > setup-db.sql <<-EOF
    CREATE DATABASE ecomdb;
    CREATE USER 'ecomuser'@'localhost' IDENTIFIED BY 'ecompassword';
    GRANT ALL PRIVILEGES ON *.* TO 'ecomuser'@'localhost';
    FLUSH PRIVILEGES;
EOF
sudo mysql < setup-db.sql
echo "============================================================================"
echo

# Load Product Inventory Information to database
echo "============Load Product Inventory Information to database=================="
echo
cat > db-load-script.sql <<-EOF
USE ecomdb;
CREATE TABLE products (id mediumint(8) unsigned NOT NULL auto_increment,Name varchar(255) default NULL,Price varchar(255) default NULL, ImageUrl varchar(255) default NULL,PRIMARY KEY (id)) AUTO_INCREMENT=1;

INSERT INTO products (Name,Price,ImageUrl) VALUES ("Laptop","100","c-1.png"),("Drone","200","c-2.png"),("VR","300","c-3.png"),("Tablet","50","c-5.png"),("Watch","90","c-6.png"),("Phone Covers","20","c-7.png"),("Phone","80","c-8.png"),("Laptop","150","c-4.png");

EOF

sudo mysql < db-load-script.sql
echo "============================================================================"
echo

# Install required packages
echo "======================Install required packages============================="
echo
sudo yum install -y httpd php php-mysqlnd
sudo firewall-cmd --permanent --zone=public --add-port=80/tcp
sudo firewall-cmd --reload
echo "============================================================================"
echo

# Configure httpd
echo "============================Configure httpd================================="
echo
sudo sed -i 's/index.html/index.php/g' /etc/httpd/conf/httpd.conf
echo "============================================================================"
echo

# Start httpd
echo "==============================Start httpd==================================="
echo
sudo systemctl start httpd
sudo systemctl enable httpd
echo "============================================================================"
echo

# Download code
echo "=============================Download code==================================="
echo
sudo yum install -y git
sudo git clone https://github.com/kodekloudhub/learning-app-ecommerce.git /var/www/html/
sudo sed -i 's#// \(.*mysqli_connect.*\)#\1#' /var/www/html/index.php
sudo sed -i 's#// \(\$link = mysqli_connect(.*172\.20\.1\.101.*\)#\1#; s#^\(\s*\)\(\$link = mysqli_connect(\$dbHost, \$dbUser, \$dbPassword, \$dbName);\)#\1// \2#' /var/www/html/index.php
sudo sed -i 's/172.20.1.101/localhost/g' /var/www/html/index.php
echo "============================================================================"
echo

# Create and Configure the .env File
echo "================Create and Configure the .env File=========================="
echo
cat > /var/www/html/.env <<-EOF
DB_HOST=localhost
DB_USER=ecomuser
DB_PASSWORD=ecompassword
DB_NAME=ecomdb
EOF
echo "============================================================================"
echo

# Test
echo "==================================Test======================================="
echo
curl http://localhost
echo "============================================================================"
echo
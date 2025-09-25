#!/bin/bash
set -e

SONAR_DIR="/opt/sonarqube"

echo "🛠️ Docker and docker-compose are being installed..."
apt update
apt install -y docker.io docker-compose

echo "📁 Creating the SonarQube directory..."
mkdir -p $SONAR_DIR

echo "📂 Copying the docker-compose and .env files to $SONAR_DIR and running the script from there."
cp ./docker-compose.yml $SONAR_DIR/
cp ./.env $SONAR_DIR/

cd $SONAR_DIR

echo "🚀 Starting SonarQube services..."
docker-compose up -d

echo "📝 Creating systemd service..."

cat <<EOF > /etc/systemd/system/sonarqube.service
[Unit]
Description=SonarQube Docker Compose Service
Requires=docker.service
After=docker.service

[Service]
WorkingDirectory=$SONAR_DIR
ExecStart=/usr/bin/docker-compose up -d
ExecStop=/usr/bin/docker-compose down
RemainAfterExit=yes
TimeoutStartSec=0

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable sonarqube
systemctl start sonarqube

echo ""
echo "✅ Setup is complete! You can now configure your AWS ALB."
echo "🛠 For service management:"
echo "    systemctl status sonarqube"
echo "    systemctl restart sonarqube"
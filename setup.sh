#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "Starting deployment setup for Logistic Regression API on Port 5003..."

# 1. System Updates
echo "Updating system packages..."
sudo apt-get update -y
sudo apt-get upgrade -y

# 2. Install Python, Pip, and Venv if not installed (usually installed globally on the EC2 but good as fallback)
echo "Installing Python and dependencies..."
sudo apt-get install -y python3 python3-pip python3-venv

# 3. Create and Activate Virtual Environment
echo "Creating virtual environment..."
python3 -m venv venv
source venv/bin/activate

# 4. Install Python Requirements
echo "Installing Python packages..."
pip install -r requirements.txt

# 5. Train Model (If not already trained)
echo "Training the model..."
python train.py

# 6. Setup systemd service for Gunicorn
echo "Configuring systemd service..."

SERVICE_FILE="/etc/systemd/system/lr_flask.service"

sudo bash -c "cat > $SERVICE_FILE" << EOF
[Unit]
Description=Gunicorn instance to serve Logistic Regression Application
After=network.target

[Service]
User=ubuntu
Group=www-data
WorkingDirectory=$(pwd)
Environment="PATH=$(pwd)/venv/bin"
ExecStart=$(pwd)/venv/bin/gunicorn --workers 3 --bind 0.0.0.0:5003 app:app

[Install]
WantedBy=multi-user.target
EOF

# 7. Enable and Start the Service
echo "Enabling and starting the service..."
sudo systemctl daemon-reload
sudo systemctl start lr_flask
sudo systemctl enable lr_flask

# 8. Check Service Status
echo "Deployment Complete. Service Status:"
sudo systemctl status lr_flask --no-pager

echo ""
echo "Logistic Regression Application deployed successfully and should be running on Port 5003."
echo "You can check live logs with: sudo journalctl -u lr_flask -f"

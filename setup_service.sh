#!/bin/bash

# Battery Monitor Service Setup Script
# This script automates the systemd service setup process

set -e  # Exit on any error

SCRIPT_DIR=$(dirname "$(realpath "$0")")
SERVICE_NAME="battery-monitor.service"
SERVICE_FILE="$HOME/.config/systemd/user/$SERVICE_NAME"

echo "🔋 Battery Monitor Service Setup"
echo "================================"

# Check if script exists and is executable
if [[ ! -f "$SCRIPT_DIR/charge_control" ]]; then
    echo "❌ Error: charge_control script not found in $SCRIPT_DIR"
    exit 1
fi

if [[ ! -x "$SCRIPT_DIR/charge_control" ]]; then
    echo "📝 Making charge_control executable..."
    chmod +x "$SCRIPT_DIR/charge_control"
fi

# Create systemd user directory
echo "📁 Creating systemd user directory..."
mkdir -p ~/.config/systemd/user

# Create service file
echo "📄 Creating service file at $SERVICE_FILE..."
cat > "$SERVICE_FILE" << EOF
[Unit]
Description=Battery Monitor Service
After=graphical-session.target

[Service]
Type=simple
ExecStart=$SCRIPT_DIR/charge_control
Restart=always
RestartSec=10
Environment=DISPLAY=:0
Environment=PULSE_RUNTIME_PATH=/run/user/%i/pulse

[Install]
WantedBy=default.target
EOF

echo "✅ Service file created successfully!"

# Reload systemd daemon
echo "🔄 Reloading systemd user daemon..."
systemctl --user daemon-reload

# Enable the service
echo "🚀 Enabling service to start automatically..."
systemctl --user enable "$SERVICE_NAME"

# Start the service
echo "▶️  Starting service..."
systemctl --user start "$SERVICE_NAME"

# Check service status
echo ""
echo "📊 Service Status:"
systemctl --user status "$SERVICE_NAME" --no-pager -l

echo ""
echo "🎉 Setup completed successfully!"
echo ""
echo "Useful commands:"
echo "  View status:    systemctl --user status $SERVICE_NAME"
echo "  View logs:      journalctl --user -u $SERVICE_NAME -f"
echo "  Stop service:   systemctl --user stop $SERVICE_NAME"
echo "  Start service:  systemctl --user start $SERVICE_NAME"
echo "  Restart:        systemctl --user restart $SERVICE_NAME"
echo ""
echo "To enable service at boot (optional):"
echo "  sudo loginctl enable-linger \$USER"
echo ""
echo "Log file location: $SCRIPT_DIR/battery_monitor.log"
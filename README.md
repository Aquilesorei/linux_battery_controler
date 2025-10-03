# Battery Controller

A Linux battery monitoring and alert system that provides audio and desktop notifications when battery levels reach configurable thresholds.

## Features

- 🔋 **Configurable Battery Thresholds**: Set custom low and full battery percentage alerts
- 🔊 **Audio Notifications**: Plays sound alerts for low and full battery states
- 📧 **Desktop Notifications**: Shows system notifications using `notify-send`
- ⚙️ **Configurable Settings**: INI-based configuration file for easy customization
- 📝 **Logging Support**: Optional logging with timestamps for monitoring
- 🎯 **Smart Intervals**: Different check intervals based on battery state
- 🛡️ **Error Handling**: Graceful handling of missing files and system interrupts

## Project Structure

```
battery_conrtroler/
├── charge_control              # Main battery monitoring script
├── battery_monitor.ini         # Configuration file
├── battery_monitor_help.txt    # Service management commands
├── setup_service.sh            # Automated systemd service setup script
├── audio/                      # Audio notification files
│   ├── battery_full.wav        # Sound for full battery alert
│   ├── battery_full.mp3        # Alternative format
│   ├── battery_low.wav         # Sound for low battery alert
│   └── battery_low.mp3         # Alternative format
└── README.md                   # This file
```

## Prerequisites

- Linux system with `/sys/class/power_supply/BAT1/` battery interface
- `notify-send` (usually part of libnotify-bin package)
- Audio system with `paplay` (PulseAudio) or `aplay` (ALSA)
- Bash shell

## Installation

1. Clone or download this repository
2. Make the script executable:
   ```bash
   chmod +x charge_control
   ```

## Configuration

Edit the `battery_monitor.ini` file to customize the behavior:

```ini
[settings]
; Battery percentage thresholds
low_threshold=25        # Alert when battery drops below this %
full_threshold=80       # Alert when battery reaches this % while charging

; Check intervals in seconds  
check_interval_low=60   # Check frequency when battery < full_threshold
check_interval_high=30  # Check frequency when battery >= full_threshold

; Logging configuration
enable_logging=true
log_file="battery_monitor.log"

; Sound file paths (relative to script directory)
battery_low_sound="audio/battery_low.wav"
battery_full_sound="audio/battery_full.wav"
```

## Usage

### Run Once
```bash
./charge_control
```

### Setup as Systemd Service (Recommended)

For continuous monitoring, set up the battery controller as a systemd user service.

#### Quick Setup (Automated)

Use the provided setup script for automatic configuration:

```bash
./setup_service.sh
```

This script will:
- Create the systemd service file with correct paths
- Enable and start the service automatically
- Show you the service status and useful commands

#### Manual Setup (Step by Step)

#### 1. Create the Service File

Create a systemd service file:

```bash
# Create the systemd user directory if it doesn't exist
mkdir -p ~/.config/systemd/user

# Create the service file
cat > ~/.config/systemd/user/battery-monitor.service << 'EOF'
[Unit]
Description=Battery Monitor Service
After=graphical-session.target

[Service]
Type=simple
ExecStart=/home/aquiles/battery_conrtroler/charge_control
Restart=always
RestartSec=10
Environment=DISPLAY=:0
Environment=PULSE_RUNTIME_PATH=/run/user/%i/pulse

[Install]
WantedBy=default.target
EOF
```

**Important:** Replace `/home/aquiles/battery_conrtroler/charge_control` with the actual absolute path to your script.

#### 2. Enable and Start the Service

```bash
# Reload systemd user daemon
systemctl --user daemon-reload

# Enable the service to start automatically on login
systemctl --user enable battery-monitor.service

# Start the service immediately
systemctl --user start battery-monitor.service
```

#### 3. Service Management Commands

```bash
# Check service status
systemctl --user status battery-monitor.service

# View service logs
journalctl --user -u battery-monitor.service -f

# Stop the service
systemctl --user stop battery-monitor.service

# Restart the service
systemctl --user restart battery-monitor.service

# Disable auto-start
systemctl --user disable battery-monitor.service
```

#### 4. Enable User Services at Boot (Optional)

To ensure the service starts even when you're not logged in:

```bash
# Enable lingering for your user
sudo loginctl enable-linger $USER
```

### Alternative: Run Once

For testing or one-time use:

```bash
./charge_control
```

### View Logs
```bash
tail -f battery_monitor.log
```

## How It Works

1. **Monitoring**: The script continuously monitors battery capacity and charging status from `/sys/class/power_supply/BAT1/`
2. **Low Battery Alert**: When battery drops below the low threshold and is not charging, it triggers:
   - Desktop notification
   - Audio alert (battery_low.wav)
3. **Full Battery Alert**: When battery reaches the full threshold while still charging, it triggers:
   - Desktop notification
   - Audio alert (battery_full.wav)
4. **Smart Intervals**: Uses different check intervals based on battery level to optimize performance
5. **Logging**: Optionally logs all events with timestamps for debugging and monitoring

## Audio Files

The project includes audio notification files in both WAV and MP3 formats:
- `battery_low.wav/mp3`: Played when battery is low
- `battery_full.wav/mp3`: Played when battery is full

The script tries `paplay` first (PulseAudio), then falls back to `aplay` (ALSA) if needed.

## Troubleshooting

### Battery Path Issues
If your system uses a different battery path, check:
```bash
ls /sys/class/power_supply/
```
And update the script accordingly (lines 85, 91-92 in `charge_control`).

### Audio Issues
- Ensure audio files exist in the `audio/` directory
- Check if `paplay` or `aplay` commands work manually
- Verify audio system is running

### Service Issues
- **Service fails to start**: Check the service status and logs:
  ```bash
  systemctl --user status battery-monitor.service
  journalctl --user -u battery-monitor.service -n 20
  ```
- **No audio notifications**: Ensure `PULSE_RUNTIME_PATH` environment variable is correct in the service file
- **No desktop notifications**: Make sure `DISPLAY=:0` is set correctly in the service file
- **Service doesn't start at boot**: Enable user lingering:
  ```bash
  sudo loginctl enable-linger $USER
  ```
- **Wrong script path**: Update the `ExecStart` path in the service file to match your installation location

### Permission Issues
- Make sure the script is executable: `chmod +x charge_control`
- Check that the user has access to battery information files

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is open source. Feel free to use, modify, and distribute as needed.

## Author

Created for personal battery management on Linux systems.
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

### Run as Background Service
For continuous monitoring, you can run it as a systemd user service:

```bash
# Check service status
systemctl --user status battery-monitor.service

# Start the service
systemctl --user start battery-monitor.service

# Stop the service
systemctl --user stop battery-monitor.service

# Restart the service
systemctl --user restart battery-monitor.service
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
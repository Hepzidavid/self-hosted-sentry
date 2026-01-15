#!/bin/bash

LOG_FILE="/var/log/application.log"
ARCHIVE_DIR="/var/log/application"
RETENTION_DAYS=5
DATE=$(date +"%d-%m-%Y")

# Check if log file exists
if [ ! -f "$LOG_FILE" ]; then
    echo "$(date '+%d-%m-%Y %H:%M:%S') WARNING: Log file not found: $LOG_FILE"
    exit 0
fi

# Check permissions
if [ ! -r "$LOG_FILE" ] || [ ! -w "$LOG_FILE" ]; then
    echo "$(date '+%d-%m-%Y %H:%M:%S') ERROR: Permission issue on $LOG_FILE"
    exit 1
fi

# Create archive directory if missing
if [ ! -d "$ARCHIVE_DIR" ]; then
    mkdir -p "$ARCHIVE_DIR" || { echo "ERROR: Failed to create archive directory"; exit 1; }
fi

# Archive current log
ARCHIVE_FILE="${ARCHIVE_DIR}/application-${DATE}.log"

if [ ! -f "${ARCHIVE_FILE}.gz" ]; then
    cp "$LOG_FILE" "$ARCHIVE_FILE" || { echo "ERROR: Failed to copy log file"; exit 1; }

    # Truncate active log so app continues writing
    : > "$LOG_FILE"

    # Compress the archived log
    gzip "$ARCHIVE_FILE"
fi

# Remove archived logs older than 5 days
find "$ARCHIVE_DIR" -type f -name "application-*.log.gz" -mtime +$RETENTION_DAYS -exec rm -f {} \;

exit 0

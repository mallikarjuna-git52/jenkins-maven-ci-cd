#!/bin/bash

set -Eeuo pipefail

JENKINS_HOME="/var/lib/jenkins"
BACKUP_DIR="/home/user/Desktop/Development/jenkins/backups"
DATE=$(date +%F_%H-%M-%S)
BACKUP_FILE="$BACKUP_DIR/jenkins-backup-$DATE.tar.gz"

mkdir -p "$BACKUP_DIR"

if ! systemctl is-active --quiet jenkins; then
    echo "ERROR: Jenkins is not running. Aborting backup."
    exit 1
fi

WAS_ACTIVE=true

restart_jenkins() {
    if [ "$WAS_ACTIVE" = true ]; then
        echo "Starting Jenkins..."
        systemctl start jenkins
    fi
}

trap restart_jenkins EXIT

echo "Stopping Jenkins..."
systemctl stop jenkins

echo "Creating backup..."
tar -czpf "$BACKUP_FILE" -C /var/lib jenkins

echo "Verifying backup..."
tar -tzf "$BACKUP_FILE" > /dev/null

echo "Backup created successfully!"

restart_jenkins
WAS_ACTIVE=false

echo "Checking Jenkins status..."
systemctl is-active --quiet jenkins

echo "Applying 7-backup retention policy..."

find "$BACKUP_DIR" -maxdepth 1 -type f \
-name 'jenkins-backup-*.tar.gz' -printf '%f\n' |
sort -r | tail -n +8 |
while IFS= read -r file; do
    rm -- "$BACKUP_DIR/$file"
done

echo "Backup process completed successfully!"

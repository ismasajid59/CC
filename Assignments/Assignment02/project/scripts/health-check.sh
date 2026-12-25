#!/usr/bin/env bash

set -u

LOG_FILE=/var/log/backend-health.log

BACKENDS=("$@")

if [ "$#" -ne 3 ]; then
    echo "Usage: health-check.sh IP1 IP2 IP3"
    exit 1
fi

while true; do
    for i in "${!BACKENDS[@]}"; do

        ip="${BACKENDS[$i]}"
        name="web-$((i+1))"
        timestamp=$(date '+%Y-%m-%d %H:%M:%S')

        if curl -fsS --max-time 3 \
            "http://$ip/" > /dev/null 2>&1; then

            echo "$timestamp | $name | $ip | HEALTHY" \
                | tee -a "$LOG_FILE"

        else

            echo "$timestamp | ALERT | $name | $ip | DOWN" \
                | tee -a "$LOG_FILE"

            logger -p user.warning \
                "Backend health alert: $name ($ip) is DOWN"
        fi

    done

    sleep 30
done

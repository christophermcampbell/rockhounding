#!/bin/sh
# Pull the latest collection export (run nightly by cron).
cd "$(dirname "$0")" && git pull --ff-only -q && echo "$(date): updated"

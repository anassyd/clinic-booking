#!/bin/sh
# CONTAINER_ROLE=app runs migrations (and the one-time demo seed); queue/scheduler just start.
set -e

php artisan optimize

if [ "${CONTAINER_ROLE:-app}" = "app" ]; then
    php artisan migrate --force
    if [ "${SEED_DEMO:-false}" = "true" ] && [ ! -f storage/app/.seeded ]; then
        php artisan db:seed --force
        touch storage/app/.seeded
    fi
    # compose waits for this file before starting the queue worker and the scheduler
    touch /tmp/ready
fi

exec "$@"

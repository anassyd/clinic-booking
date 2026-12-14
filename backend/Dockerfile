# Laravel API image: one image, three roles (php-fpm / queue worker / scheduler) picked by the compose command.

FROM composer:2 AS vendor
WORKDIR /app
COPY composer.json composer.lock ./
RUN composer install --no-dev --no-scripts --no-autoloader --no-interaction --prefer-dist --ignore-platform-reqs

FROM php:8.4-fpm-alpine

# intl → Hijri dates in notifications, pcntl → graceful queue:work restarts
COPY --from=mlocati/php-extension-installer /usr/bin/install-php-extensions /usr/local/bin/
RUN install-php-extensions pdo_mysql pdo_sqlite intl opcache pcntl bcmath \
    && apk add --no-cache tzdata

COPY docker/php.ini /usr/local/etc/php/conf.d/zz-app.ini
COPY docker/entrypoint.sh /usr/local/bin/entrypoint
RUN chmod +x /usr/local/bin/entrypoint

WORKDIR /var/www/html
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer
COPY --from=vendor /app/vendor ./vendor
COPY . .
RUN composer dump-autoload --no-dev --optimize --classmap-authoritative \
    && php artisan package:discover --ansi \
    && rm /usr/local/bin/composer \
    && mkdir -p storage/framework/cache storage/framework/sessions storage/framework/views storage/logs storage/app \
    && chown -R www-data:www-data /var/www/html

USER www-data
ENV TZ=Asia/Riyadh
EXPOSE 9000
ENTRYPOINT ["entrypoint"]
CMD ["php-fpm"]

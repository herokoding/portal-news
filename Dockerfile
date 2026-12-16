# ---------------------------------------------------------------------------
# Laravel 8 - image development (PHP 8.1 CLI)
# Dipakai oleh docker-compose.yml (service "app")
# ---------------------------------------------------------------------------
FROM php:8.1-cli

# Paket sistem + ekstensi PHP yang dibutuhkan Laravel 8
RUN apt-get update && apt-get install -y --no-install-recommends \
        git \
        unzip \
        libzip-dev \
        libicu-dev \
        libpng-dev \
        libjpeg62-turbo-dev \
        libfreetype6-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j"$(nproc)" \
        pdo_mysql \
        bcmath \
        gd \
        zip \
        intl \
        exif \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Composer dari image resmi
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

# Layer dependency dulu supaya build ulang lebih cepat saat kode berubah
COPY composer.json composer.lock ./
RUN composer install --prefer-dist --no-interaction --no-scripts --no-autoloader

# Salin sisa project (vendor & node_modules dikecualikan lewat .dockerignore)
COPY . .

# Autoload + registrasi package Laravel
RUN composer dump-autoload --optimize --no-scripts \
    && php artisan package:discover --ansi || true

EXPOSE 8000

CMD ["php", "artisan", "serve", "--host=0.0.0.0", "--port=8000"]

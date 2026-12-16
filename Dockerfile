FROM php:8.4-fpm

# ដំឡើង System dependencies និង PHP extensions (បន្ថែម libzip-dev, libicu-dev, intl, zip)
RUN apt-get update && apt-get install -y \
    git curl libpng-dev libonig-dev libxml2-dev libzip-dev libicu-dev zip unzip \
    && docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd zip intl \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# ទាញយក Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# កំណត់ទីតាំងធ្វើការក្នុង Container
WORKDIR /var/www

# ចម្លងកូដ Project ចូលទៅក្នុង Container
COPY . .

# បង្កើត Folder storage និង bootstrap/cache ប្រសិនបើមិនទាន់មាន រួចកំណត់សិទ្ធិ
RUN mkdir -p /var/www/storage/framework/{sessions,views,cache} /var/www/bootstrap/cache \
    && chown -R www-data:www-data /var/www/storage /var/www/bootstrap/cache \
    && chmod -R 775 /var/www/storage /var/www/bootstrap/cache

# ដំឡើង Laravel packages
RUN composer install --no-interaction --optimize-autoloader --no-dev

EXPOSE 9000
CMD ["php-fpm"]

FROM php:8.6-alpine AS base

FROM base AS builder

RUN apk add --no-cache --virtual .mbdeps $PHPIZE_DEPS oniguruma-dev && docker-php-ext-install mbstring

# renovate: datasource=github-releases depName=phar-io/phive
ARG PHIVE_VERSION=0.16.0

RUN curl -fsSL -o phive.phar https://github.com/phar-io/phive/releases/download/${PHIVE_VERSION}/phive-${PHIVE_VERSION}.phar && \
    curl -fsSL -o phive.phar.asc https://github.com/phar-io/phive/releases/download/${PHIVE_VERSION}/phive-${PHIVE_VERSION}.phar.asc && \
    apk add --no-cache --virtual .gpg gpg gpg-agent && \
    gpg --keyserver hkps://keys.openpgp.org --recv-keys 0x9D8A98B29B2D5D79 && \
    gpg --verify phive.phar.asc phive.phar && \
    chmod +x phive.phar

# renovate: datasource=packagist depName=squizlabs/php_codesniffer
ARG PHPCS_VERSION=4.0.4

RUN ./phive.phar install --trust-gpg-keys 5CB4F778BF9BC4FB67AE511D96E91A992CF22FF4 phpcs@$PHPCS_VERSION
RUN ./phive.phar install --trust-gpg-keys 5CB4F778BF9BC4FB67AE511D96E91A992CF22FF4 phpcbf@$PHPCS_VERSION

RUN /tools/phpcs --version
RUN /tools/phpcbf --version

FROM base

COPY --from=builder /tools/phpcs /usr/bin/phpcs
COPY --from=builder /tools/phpcbf /usr/bin/phpcbf
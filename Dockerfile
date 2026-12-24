FROM httpd:2.4 AS base

COPY index.html /usr/local/apache2/htdocs/

EXPOSE 80

CMD ["httpd-foreground"]
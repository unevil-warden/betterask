FROM nginx:1.27-alpine

ENV PORT=8080

COPY deploy/nginx.conf.template /etc/nginx/templates/default.conf.template
COPY index.html /usr/share/nginx/html/index.html
COPY betterask-extension.zip /usr/share/nginx/html/betterask-extension.zip

EXPOSE 8080

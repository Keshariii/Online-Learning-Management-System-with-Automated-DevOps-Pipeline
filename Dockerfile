FROM nginx:alpine
COPY index.html /usr/share/nginx/html/index.html
COPY server-info.sh /docker-entrypoint.d/99-server-info.sh
RUN chmod +x /docker-entrypoint.d/99-server-info.sh
EXPOSE 80

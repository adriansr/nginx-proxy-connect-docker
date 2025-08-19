FROM debian:bookworm-slim AS build
USER root
RUN apt-get update && apt-get install -y clang curl libssl-dev libz-dev libpcre3-dev make
COPY nginx-1.28.0 /src
COPY ngx_http_proxy_connect_module /src/ngx_http_proxy_connect_module
#USER nobody
WORKDIR /src
RUN ./configure --prefix=/tmp \
    --conf-path=/etc/nginx/nginx.conf \
    --error-log-path=/dev/stderr \
    --add-module=ngx_http_proxy_connect_module \
    --with-http_ssl_module \
    --with-select_module \
    --with-poll_module \
    --with-http_auth_request_module \
    --with-http_v2_module \
    --with-http_slice_module \
    --with-stream \
    --with-stream_ssl_module \
    --with-stream_ssl_preread_module \
    --with-stream_realip_module \
    --with-threads \
    --with-compat \
    --with-http_v3_module \
    --with-debug \
    --without-http_split_clients_module \
    --without-http_referer_module \
    --without-http_proxy_module \
    --without-http_fastcgi_module \
    --without-http_uwsgi_module \
    --without-http_scgi_module \
    --without-http_memcached_module \
    --without-http-cache \
    --without-http_upstream_hash_module \
    --without-http_upstream_ip_hash_module \
    --without-http_upstream_least_conn_module \
    --without-http_upstream_random_module \
    --without-http_upstream_keepalive_module \
    --without-http_upstream_zone_module \
    --without-stream_geo_module
RUN make -j4
RUN make install

FROM debian:bookworm-slim AS nginx
COPY --from=build /etc/mime.types /etc/mime.types
COPY --from=build /etc/nginx /etc/nginx
COPY --from=build /tmp/html /var/lib/html
COPY --from=build /tmp/sbin /app
COPY --from=build /usr/lib/*-linux-gnu/libssl.so* /usr/lib/
COPY --from=build /usr/lib/*-linux-gnu/libcrypto.so* /usr/lib/
COPY --from=build /usr/lib/*-linux-gnu/libpcre.so* /usr/lib/
USER nobody
ENTRYPOINT [ "/app/nginx" ]
EXPOSE 8080
CMD [ "-g", "error_log /dev/stderr warn; pid /tmp/nginx.pid; daemon off;" ]

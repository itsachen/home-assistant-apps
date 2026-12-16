FROM ghcr.io/shishobooks/shisho:0.14.2

RUN apk add --no-cache cifs-utils jq nginx

COPY ingress.conf /etc/nginx/http.d/default.conf
COPY run.sh /run.sh
RUN chmod a+x /run.sh

ENTRYPOINT ["/run.sh"]

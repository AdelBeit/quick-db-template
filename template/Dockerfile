FROM alpine:3.19

WORKDIR /pb

ARG PB_VERSION=0.35.1
ADD https://github.com/pocketbase/pocketbase/releases/download/v${PB_VERSION}/pocketbase_${PB_VERSION}_linux_amd64.zip /pb/pb.zip

RUN unzip /pb/pb.zip -d /pb && chmod +x /pb/pocketbase && rm /pb/pb.zip

EXPOSE 8090
VOLUME ["/pb/pb_data"]

COPY entrypoint.sh /pb/entrypoint.sh
RUN chmod +x /pb/entrypoint.sh

CMD ["/pb/entrypoint.sh"]

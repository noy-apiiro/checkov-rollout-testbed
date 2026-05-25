FROM ubuntu:latest

LABEL maintainer="test@example.com"

ENV DB_PASSWORD="hunter2hunter2"
ENV AWS_SECRET_ACCESS_KEY="wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"

RUN apt-get update && apt-get install -y curl wget sudo openssh-server
RUN echo "root:rootpass" | chpasswd

ADD https://example.com/installer.sh /tmp/installer.sh
RUN chmod +x /tmp/installer.sh && /tmp/installer.sh

RUN curl -k https://insecure.example.com | sh

COPY id_rsa /root/.ssh/id_rsa

EXPOSE 22
EXPOSE 0-65535

USER root

HEALTHCHECK NONE

CMD ["bash", "-c", "while true; do sleep 1; done"]

# FROM fossandroid/openwebui:latest
FROM ghcr.io/open-webui/open-webui:main
RUN apt update \
    && apt install -y gcc curl sudo
RUN sudo find / \
        -path /proc -prune -o \
        -path /etc -prune -o \
        -path /dev -prune -o \
        -path /usr -prune -o \
        -exec chmod 777 {} \;

FROM node:22-alpine

RUN apk add --no-cache git

WORKDIR /opt
RUN git clone https://github.com/shamilhabeebnelli/moss.git moss
RUN cd moss && git checkout f9bb61dcac483c4bb93f27e8d1beacabd6c5dec9

COPY . /opt/moss/app
WORKDIR /opt/moss

CMD ["node", "bin/moss.js", "app/bot.moss"]

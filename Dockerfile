FROM alpine/git AS base

ARG TAG=latest
RUN git clone https://github.com/antfu-collective/icones.git && \
    cd icones && \
    ([[ "$TAG" = "latest" ]] || git checkout ${TAG}) && \
    rm -rf .git

FROM --platform=$BUILDPLATFORM node:alpine AS build

WORKDIR /icones
COPY --from=base /git/icones .
RUN npm install --global pnpm && \
    pnpm install --frozen-lockfile && \
    pnpm build

FROM joseluisq/static-web-server

COPY --from=build /icones/dist ./public

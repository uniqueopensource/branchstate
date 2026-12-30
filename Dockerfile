FROM node:24-bookworm-slim AS dashboard
WORKDIR /src
COPY packages/dashboard packages/dashboard
RUN npm --prefix packages/dashboard run build

FROM rust:1-bookworm AS build
WORKDIR /src
COPY . .
COPY --from=dashboard /src/packages/dashboard/dist packages/dashboard/dist
RUN cargo build --release --locked

FROM debian:bookworm-slim
COPY --from=build /src/target/release/branchstate /usr/local/bin/branchstate
WORKDIR /project
ENTRYPOINT ["branchstate"]
CMD ["--help"]

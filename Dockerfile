FROM rust:1-trixie AS build
WORKDIR /app
COPY src/native src/native
COPY src/resources src/resources
COPY src/bot src/bot
RUN cargo build --release --locked --manifest-path src/native/Cargo.toml
RUN cargo build --release --locked --manifest-path src/bot/Cargo.toml

FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates libstdc++6 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY src/runtime src/runtime
COPY src/bin/linux-x86_64 src/bin/linux-x86_64
RUN chmod +x src/bin/linux-x86_64/*
COPY --from=build /app/src/native/target/release/luraph-deob src/native/target/release/luraph-deob
COPY --from=build /app/src/bot/target/release/deob-bot /usr/local/bin/deob-bot
CMD ["deob-bot"]

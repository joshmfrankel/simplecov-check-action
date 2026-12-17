# ruby:4.0.10-slim-trixie (linux/amd64)
FROM ruby@sha256:ccc1edd476db7b9ac55a25140cbb31b9f8a2cd0499e83077244833dc82a20c36

RUN useradd --uid 1001 --create-home --shell /bin/bash appuser

COPY lib /action/lib

USER appuser

CMD ["ruby", "/action/lib/main.rb"]

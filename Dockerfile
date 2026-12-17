FROM ruby:4.0.10-slim

COPY lib /action/lib

CMD ["ruby", "/action/lib/main.rb"]

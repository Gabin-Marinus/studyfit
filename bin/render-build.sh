#!/usr/bin/env bash
# Build step for Render (see render.yaml).
set -o errexit

bundle install
bin/rails assets:precompile
bin/rails assets:clean
bin/rails db:prepare

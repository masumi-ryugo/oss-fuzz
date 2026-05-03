# Copyright 2026 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
################################################################################

FROM gcr.io/oss-fuzz-base/base-builder-rust

RUN rustup update nightly && rustup component add --toolchain nightly rust-src

# Pre-fetch seed corpora maintained by the Apache Arrow project.
RUN git clone --depth 1 https://github.com/apache/arrow-testing.git $SRC/arrow-testing

# TODO: switch to apache/arrow-rs once the upstream `fuzz/` PR is merged.
RUN git clone --depth 1 --branch fuzz/initial-harnesses \
    https://github.com/masumi-ryugo/arrow-rs.git $SRC/arrow-rs

WORKDIR $SRC/arrow-rs
COPY build.sh $SRC/

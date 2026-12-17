#! /bin/bash
# Copyright 2025 LUCI Mobility, Inc.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#    https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# Publishes a built docs site to the SDK site under ros2/docs/, replacing what is there.
# Usage: SDK_SITE_BUCKET=... SDK_SITE_DISTRIBUTION_ID=... ./publish-docs.sh <built-site-dir>
set -euo pipefail

: "${SDK_SITE_BUCKET:?}" "${SDK_SITE_DISTRIBUTION_ID:?}"
SITE=${1:?usage: publish-docs.sh <built-site-dir>}

aws s3 sync --only-show-errors --delete "$SITE" "s3://$SDK_SITE_BUCKET/ros2/docs"
aws cloudfront create-invalidation --distribution-id "$SDK_SITE_DISTRIBUTION_ID" \
    --paths "/ros2/docs/*" > /dev/null

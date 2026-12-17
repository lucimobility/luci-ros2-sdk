#! /bin/bash
# Copyright 2026 LUCI Mobility, Inc.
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

set -ex

SDK_REPO=luci-ros2-sdk
MESSAGE_REPO=luci-ros2-msgs
GRPC_REPO=luci-ros2-grpc
TRANSFORMS_REPO=luci-ros2-transforms
KEYBOARD_REPO=luci-ros2-keyboard-teleop
THIRD_PARTY_REPO=luci-ros2-third-party

# Set up a working dir at the root level of the luci-ros2-sdk repo
mkdir tmp
cd tmp

# Move all checked out repos into tmp directory
mv ../../$MESSAGE_REPO .
mv ../../$GRPC_REPO .
mv ../../$TRANSFORMS_REPO .
mv ../../$KEYBOARD_REPO .
mv ../../$THIRD_PARTY_REPO .
mv ../../$DOCS_REPO .

# Start with fresh file structure
rm -rf $DOCS_REPO/source_files
mkdir $DOCS_REPO/source_files

# Copy doc files from all repos above to docs repo
mkdir $DOCS_REPO/source_files/3_Packages
cp -r $GRPC_REPO/docs/ $DOCS_REPO/source_files/3_Packages/'GRPC Interface'
cp -r $MESSAGE_REPO/docs/ $DOCS_REPO/source_files/3_Packages/'Messages'
cp -r $TRANSFORMS_REPO/docs/ $DOCS_REPO/source_files/3_Packages/Transforms
cp -r $KEYBOARD_REPO/docs/ $DOCS_REPO/source_files/3_Packages/'Basic Teleop'
cp -r $THIRD_PARTY_REPO/docs/ $DOCS_REPO/source_files/3_Packages/'Third Party'
cp -r ../docs/* $DOCS_REPO/source_files/

# Generate the static site into $DOCS_REPO/build, which the workflow publishes
cd $DOCS_REPO

# Install the docs site's dependencies from its lockfile (node_modules is not committed)
npm ci --no-audit --no-fund

if [[ $BUILD_TYPE == "production" ]];
then 
    npm run docusaurus docs:version $REF_NAME
fi

npm run build

# A release pushes its new version snapshot to the docs repo. Every later build rebuilds all
# versions from those snapshots, and publishing replaces the whole site, so the push has to
# succeed before the workflow publishes. Other builds have nothing to keep: source_files is
# regenerated on every run.
if [[ $BUILD_TYPE == "production" ]];
then
    git config --local user.email "41898282+github-actions[bot]@users.noreply.github.com"
    git config --local user.name "github-actions[bot]"
    git add .
    git commit -m "Add the $REF_NAME docs version"
    git tag -a $REF_NAME -m "Docs Release for $REF_NAME"
    git push origin main --tags
fi
#!/bin/bash
set -x
set -e
##############################
GITHUB_WORKSPACE="${PWD}"
ls -la ${GITHUB_WORKSPACE}
cd ${GITHUB_WORKSPACE}

# # ############################# 
#1. Install Dependencies and packages
echo "installing packages..."
sudo apt-get update
sudo apt-get install -y build-essential make pkg-config libglib2.0-dev zlib1g-dev libssl-dev \
      libcurl4-openssl-dev libatk1.0-dev

#################################
#cloning ttsclient
cd ../
git clone -b develop https://github.com/rdkcentral/ttsengine.git
echo "after cloning ttsclient"
ls -l
echo "Building TTSClient..."

cd ttsengine
ls -l
cmake -S . -B ../build/TTSClient \
    -DCMAKE_BUILD_TYPE=Debug \
    -DCMAKE_INSTALL_PREFIX="$GITHUB_WORKSPACE/install"

cmake --build ../build/TTSClient --parallel "$(nproc)"

echo "installing TTSClient..."
cmake --install ../build/TTSClient

find ../build/TTSClient -name "libTTSClient.so"

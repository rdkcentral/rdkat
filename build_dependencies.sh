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

############################
# Install CMake 3.22 or higher (required by CMakeLists.txt)
CMAKE_VERSION="3.22.6"
CMAKE_DIR="cmake-${CMAKE_VERSION}-linux-x86_64"

############################
# Check if cmake needs upgrade
NEED_CMAKE_INSTALL=false
if ! command -v cmake &> /dev/null; then
    echo "CMake not found, will install ${CMAKE_VERSION}"
    NEED_CMAKE_INSTALL=true
else
    CURRENT_CMAKE_VERSION=$(cmake --version | head -n1 | awk '{print $3}')
    REQUIRED_VERSION="3.22"
    if [ "$(printf '%s\n' "$REQUIRED_VERSION" "$CURRENT_CMAKE_VERSION" | sort -V | head -n1)" != "$REQUIRED_VERSION" ]; then
        echo "Current CMake version $CURRENT_CMAKE_VERSION is less than required $REQUIRED_VERSION"
        NEED_CMAKE_INSTALL=true
    fi
fi

if [ "$NEED_CMAKE_INSTALL" = true ]; then
    echo "Installing CMake ${CMAKE_VERSION}..."
    wget -q https://github.com/Kitware/CMake/releases/download/v${CMAKE_VERSION}/${CMAKE_DIR}.tar.gz
    tar -xzf ${CMAKE_DIR}.tar.gz
    sudo cp -rf ${CMAKE_DIR}/bin/* /usr/local/bin/
    sudo cp -rf ${CMAKE_DIR}/share/* /usr/local/share/
    rm -rf ${CMAKE_DIR} ${CMAKE_DIR}.tar.gz
    echo "CMake ${CMAKE_VERSION} installed successfully"
fi

# Ensure /usr/local/bin is in PATH for Coverity environment
export PATH=/usr/local/bin:$PATH

# Verify CMake installation
cmake --version
echo "CMake path: $(which cmake)"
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

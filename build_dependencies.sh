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
sudo apt-get install -y build-essential meson make pkg-config libglib2.0-dev zlib1g-dev libssl-dev \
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

############################
# Build trevor-base64
if [ ! -d "trower-base64" ]; then
git clone https://github.com/xmidt-org/trower-base64.git
fi
cd trower-base64
meson setup --warnlevel 3 --werror build
ninja -C build
ninja -C build install
cd ..
###########################################
# Clone the required repositories


git clone --branch  R4_4-RDK https://github.com/rdkcentral/ThunderTools.git

git clone --branch R4_4-RDK https://github.com/rdkcentral/Thunder.git

git clone https://github.com/rdkcentral/entservices-apis.git
git -C entservices-apis checkout "${INTERFACES_REF}"


git clone -b develop https://github.com/rdkcentral/eshelpers.git

git clone -b v1.3.0 https://github.com/rdkcentral/ralf-utils.git

git clone -b develop https://github.com/rdkcentral/libPackage.git

############################
# Build Thunder-Tools
echo "======================================================================================"
echo "building thunderTools"
cd ThunderTools
#patch -p1 < $GITHUB_WORKSPACE/Tests/patches/00010-R4.4-Add-support-for-project-dir.patch
cd -


cmake -G Ninja -S ThunderTools -B build/ThunderTools \
    -DEXCEPTIONS_ENABLE=ON \
    -DCMAKE_INSTALL_PREFIX="$GITHUB_WORKSPACE/install/usr" \
    -DCMAKE_MODULE_PATH="$GITHUB_WORKSPACE/install/tools/cmake" \
    -DGENERIC_CMAKE_MODULE_PATH="$GITHUB_WORKSPACE/install/tools/cmake" \

cmake --build build/ThunderTools --target install


############################
# Build Thunder
echo "======================================================================================"
echo "building thunder"

cd Thunder
#patch -p1 < $GITHUB_WORKSPACE/Tests/patches/Use_Legact_Alt_Based_On_ThunderTools_R4.4.3.patch
#patch -p1 < $GITHUB_WORKSPACE/Tests/patches/error_code_R4_4.patch
#patch -p1 < $GITHUB_WORKSPACE/Tests/patches/1004-Add-support-for-project-dir.patch
#patch -p1 < $GITHUB_WORKSPACE/Tests/patches/RDKEMW-733-Add-ENTOS-IDS.patch
#patch -p1 < $GITHUB_WORKSPACE/Tests/patches/Jsonrpc_dynamic_error_handling.patch
cd -

cmake -G Ninja -S Thunder -B build/Thunder \
    -DMESSAGING=ON \
    -DCMAKE_INSTALL_PREFIX="$GITHUB_WORKSPACE/install/usr" \
    -DCMAKE_MODULE_PATH="$GITHUB_WORKSPACE/install/tools/cmake" \
    -DGENERIC_CMAKE_MODULE_PATH="$GITHUB_WORKSPACE/install/tools/cmake" \
    -DBUILD_TYPE=Debug \
    -DBINDING=127.0.0.1 \
    -DPORT=55555 \
    -DEXCEPTIONS_ENABLE=ON \

cmake --build build/Thunder --target install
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

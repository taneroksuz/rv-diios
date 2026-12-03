#!/bin/bash
set -e

sudo apt-get -y install git help2man perl python3 make autoconf g++ flex bison ccache \
                        libgoogle-perftools-dev numactl perl-doc libfl2 libfl-dev \
                        zlib1g zlib1g-dev liblz4-dev

if [ -d "$BASEDIR/build/tools/verilator" ]; then
  rm -rf $BASEDIR/build/tools/verilator
fi

git clone https://github.com/verilator/verilator.git $BASEDIR/build/tools/verilator

unset VERILATOR_ROOT

cd $BASEDIR/build/tools/verilator

git pull
git checkout stable

autoconf
./configure --prefix=/usr/local

make -j$(nproc)
sudo make install

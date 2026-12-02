#!/usr/bin/env bash

set -euo pipefail 

virt-install \
	--name srv1 \
	--memory 2048 \
	--vcpus 2 \
	--disk size=20,format=qcow2 \
	--cdrom /var/lib/libvirt/images/ubuntu-24.04.5-live-server-amd64.iso \
	--osinfo ubuntu24.04 \
	--network network=default,model=virtio \
	--graphics spice

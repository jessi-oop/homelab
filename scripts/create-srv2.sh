#!/usr/bin/env bash

set -euo pipefail

virt-install \
	--name srv2 \
	--memory 2048 \
	--vcpus 2 \
	--disk size=20,format=qcow2 \
	--cdrom /var/lib/libvirt/images/Rocky-10.3-x86_64-minimal.iso \
	--osinfo rocky9 \  #host's osinfo dont have rocky10 entry yet: rocky9 defaults are close enough
	--network network=default,model=virtio \
	--graphics spice

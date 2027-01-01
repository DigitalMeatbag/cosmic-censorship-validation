#!/usr/bin/env bash
set -euo pipefail
cd /state
umask 077
image=noble-server-cloudimg-amd64.img
url=https://cloud-images.ubuntu.com/noble/20261215/$image
hash=8b30889c4dd7210ebb9a875fb57ea0a678064afcbeea2c73fc921352dacf8757
if [ ! -f "$image" ]; then curl --fail --location --retry 3 "$url" -o "$image.part"; echo "$hash  $image.part" | sha256sum -c -; mv "$image.part" "$image"; fi
echo "$hash  $image" | sha256sum -c -
if [ ! -f guest.qcow2 ]; then qemu-img create -f qcow2 -F qcow2 -b "/state/$image" guest.qcow2 72G; fi
if [ ! -f vm-ssh ]; then ssh-keygen -q -t ed25519 -N '' -f vm-ssh; fi
if [ ! -f seed.iso ]; then
key=$(cat vm-ssh.pub)
cat > /tmp/user-data <<EOF
#cloud-config
hostname: qp-cosmic-verifier
manage_etc_hosts: true
disable_root: true
ssh_pwauth: false
users:
  - name: verifier
    shell: /bin/bash
    lock_passwd: true
    ssh_authorized_keys:
      - $key
package_update: true
packages:
  - git
  - curl
  - ca-certificates
  - build-essential
  - time
  - python3
  - jq
  - pkg-config
  - libssl-dev
  - xz-utils
  - zstd
runcmd:
  - [loginctl, enable-linger, verifier]
EOF
printf 'instance-id: qp-cosmic-verifier-01\nlocal-hostname: qp-cosmic-verifier\n' >/tmp/meta-data
cloud-localds seed.iso /tmp/user-data /tmp/meta-data
fi
qemu-img info --backing-chain guest.qcow2

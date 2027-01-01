#!/usr/bin/env bash
set -euo pipefail
cd /state
restriction=${1:-off}
disk=${2:-guest.qcow2}
vcpus=${QP_VCPUS:-12}
mem=${QP_MEMORY_MIB:-22000}
case "$restriction" in off|on) ;; *) exit 2;; esac
case "$disk" in guest.qcow2|offline-smoke.qcow2|offline-smoke-48g.qcow2|verification-run.qcow2) ;; *) exit 2;; esac
case "$vcpus" in 12|16|28) ;; *) exit 2;; esac
[[ "$mem" =~ ^[0-9]+$ ]]
# QMP and SSH are confined to the launcher's loopback; never publish host ports.
exec qemu-system-x86_64 -name qp-cosmic-verifier -machine q35,accel=kvm -cpu host -smp "$vcpus" -m "$mem"   -drive file="/state/$disk",format=qcow2,if=virtio   -drive file=/state/seed.iso,format=raw,media=cdrom,readonly=on   -netdev user,id=n0,restrict="$restriction",hostfwd=tcp:127.0.0.1:2222-:22   -device virtio-net-pci,netdev=n0 -nographic -monitor none   -qmp tcp:127.0.0.1:4444,server=on,wait=off -no-reboot

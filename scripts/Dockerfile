FROM gcc@sha256:e56b7ce32fedffbaa1646113c482ec411079e577e1f59b5017c61670802d49e1
RUN apt-get update && apt-get install -y --no-install-recommends qemu-system-x86 qemu-utils cloud-image-utils openssh-client curl ca-certificates && rm -rf /var/lib/apt/lists/*

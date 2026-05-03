# ARM64 Ubuntu (native on Apple Silicon; explicit platform for multi-arch builds)
FROM --platform=linux/arm64 ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# ARM64-friendly Ubuntu mirror + kernel build/runtime tools.
RUN set -eux; \
	apt-get update; \
	apt-get install -y --no-install-recommends \
		build-essential \
		clangd \
		busybox-static \
		cpio \
		bc \
		bison \
		flex \
		libssl-dev \
		libncurses-dev \
		libelf-dev \
		kmod \
		rsync \
		xz-utils \
		file \
		ca-certificates \
		qemu-system-arm \
		qemu-utils \
		python3 \
		git \
		vim \
		curl \
		less; \
	rm -rf /var/lib/apt/lists/*

WORKDIR /workspaces

RUN printf '\nparse_git_branch() {\n  git branch --show-current 2>/dev/null\n}\n\nexport PS1='\''$(b=$(parse_git_branch); [ -n "$b" ] && echo "\\[\\e[1;33m\\][$b]\\[\\e[0m\\]")\\n\\$ '\''\n' >> /root/.bashrc

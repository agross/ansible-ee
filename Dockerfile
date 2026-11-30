FROM registry.fedoraproject.org/fedora-minimal:45

# renovate: pypi=ansible-core
ARG ANSIBLE_CORE_VERSION=2.22.1

# The following packages allow this image to be used as an ambient container
# running GitHub Actions.
#
# git: for actions/checkout to get the code.
# tar, gzip, and zstd: for actions/cache to save and restore archives.
# wget: required for the ansible/ansible-lint action.
# python3-*: required for the modules I use in my playbooks.
RUN dnf install --assumeyes \
                git \
                git-lfs \
                gh \
                jq \
                wget \
                openssh-clients \
                sshpass \
                rsync \
                sudo \
                file \
                tar \
                gzip \
                zstd \
                bzip2 \
                xz \
                python3-pip \
                python3-libdnf5 \
                python3-pyyaml \
                python3-netaddr \
                python3-passlib \
                python3-bcrypt-4.3.0 \
                python3-jmespath && \
    dnf clean all && \
    python3 -m venv --system-site-packages /opt/ansible && \
    /opt/ansible/bin/pip install --no-cache-dir "ansible-core==${ANSIBLE_CORE_VERSION}" ansible-runner && \
    test "$(/opt/ansible/bin/ansible --version | sed -n '1p')" = "ansible [core ${ANSIBLE_CORE_VERSION}]" && \
    /opt/ansible/bin/python -c 'import yaml; assert yaml.__with_libyaml__, "PyYAML requires libyaml support"'

ENV PATH="/opt/ansible/bin:${PATH}"

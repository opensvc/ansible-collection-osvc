# ansible >= 15 (ansible-core >= 2.22) needs python >= 3.13 on the controller
ARG PYTHON_IMAGE=python:3.12.16-alpine3.24
FROM ${PYTHON_IMAGE}

LABEL maintainer="OpenSVC Ansible Team <ansible@opensvc.com>"
LABEL vendor1="OpenSVC"

ARG REQUIREMENTS_FILE=requirements.txt

COPY $REQUIREMENTS_FILE /tmp
# Wheels only, no compiler: every requirement has a musllinux wheel, and the
# build toolchain, the pip cache and the alpine python3 that py-pip pulled in
# made the images 300 MB bigger.
RUN apk add --no-cache ca-certificates \
                       git \
                       openssh-client \
                       shellcheck \
                       sshpass && \
    pip install --no-cache-dir --root-user-action ignore --only-binary :all: \
                -r /tmp/$REQUIREMENTS_FILE && \
    rm -rf /tmp/*

WORKDIR /opt
ADD ansible_collections/opensvc/ /opt/opensvc/

RUN ansible-galaxy collection build --force opensvc/cluster opensvc/cluster_v3 opensvc/app && \
    for i in *.tar.gz; do ansible-galaxy collection install $i --force -p /usr/share/ansible/collections; done

WORKDIR /examples

COPY ./docker-entrypoint.sh /
ENTRYPOINT ["/docker-entrypoint.sh"]
CMD ["check-playbooks"]

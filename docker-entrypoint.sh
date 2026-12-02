#!/bin/sh
set -e

ANSIBLE_ROOT="/examples"
ANSIBLE_INVENTORY="${ANSIBLE_ROOT}/inventory"
ANSIBLE_SERVER_GROUP="clusternodes"

# the loops below run every check, and exit 1 if one of them failed
ret=0

if [ "$1" = 'get-tarball' ]; then
    echo "=> Copy collection tarball outside of container"
    cd /opt && cp -f *.tar.gz ${ANSIBLE_ROOT}/
    exit $?
fi

if [ "$1" = 'run' ]; then
    echo "=> Provision a new cluster"
    ansible-playbook -i ${ANSIBLE_INVENTORY} playbook-provision-cluster.yml --limit ${ANSIBLE_SERVER_GROUP}
    exit $?
fi

if [ "$1" = 'unprovision-cluster' ]; then
    echo "=> Unprovision services and cluster"
    read -p "Are you sure? " -n 1 -r
    echo
    ret=0
    if [[ $REPLY == 'y' ]]
    then
        ansible-playbook -i ${ANSIBLE_INVENTORY} playbook-unprovision-cluster.yml --limit ${ANSIBLE_SERVER_GROUP}
    fi
    exit $ret
fi

if [ "$1" = 'unprovision-services' ]; then
    echo "=> Unprovision services"
    read -p "Are you sure? " -n 1 -r
    echo
    ret=0
    if [[ $REPLY == 'y' ]]
    then
        ansible-playbook -i ${ANSIBLE_INVENTORY} playbook-unprovision-services.yml --limit ${ANSIBLE_SERVER_GROUP}
    fi
    exit $ret
fi

# check: former name of check-playbooks, the default command of the images
if [ "$1" = 'check-playbooks' ] || [ "$1" = 'check' ]; then
    for playbook in $(cd ${ANSIBLE_ROOT} && ls -1 *.yml)
    do
	    echo
	    echo "=> Start syntax checking & linting for playbook $playbook"
	    ansible-playbook -i ${ANSIBLE_INVENTORY} --syntax-check ${ANSIBLE_ROOT}/$playbook --limit ${ANSIBLE_SERVER_GROUP} || ret=1
	    ansible-lint -v ${ANSIBLE_ROOT}/$playbook || ret=1
	    echo "=> End of syntax checking & linting for playbook $playbook"
    done
    exit $ret
fi

if [ "$1" = 'ansible-lint-cluster-roles' ]; then
    for role in $(cd /usr/share/ansible/collections/ansible_collections/opensvc/cluster/roles && ls -1)
    do
	    echo "=> Start syntax linting for cluster role $role"
        ansible-lint /usr/share/ansible/collections/ansible_collections/opensvc/cluster/roles/$role || ret=1
        echo "=> End of syntax linting for cluster role $role"
        echo
    done
    exit $ret
fi

if [ "$1" = 'ansible-lint-cluster_v3-roles' ]; then
    for role in $(cd /usr/share/ansible/collections/ansible_collections/opensvc/cluster_v3/roles && ls -1)
    do
        echo "=> Start syntax linting for cluster role $role"
        ansible-lint /usr/share/ansible/collections/ansible_collections/opensvc/cluster_v3/roles/$role || ret=1
        echo "=> End of syntax linting for cluster role $role"
        echo
    done
    exit $ret
fi

if [ "$1" = 'ansible-lint-app-roles' ]; then
    for role in $(cd /usr/share/ansible/collections/ansible_collections/opensvc/app/roles && ls -1)
    do
	    echo "=> Start syntax linting for app role $role"
        ansible-lint /usr/share/ansible/collections/ansible_collections/opensvc/app/roles/$role || ret=1
        echo "=> End of syntax linting for app role $role"
        echo
    done
    exit $ret
fi

if [ "$1" = 'ansible-lint-collections' ]; then
    for collection in $(cd /usr/share/ansible/collections/ansible_collections/opensvc && ls -1)
    do
        echo "=> Start syntax linting for collection $collection"
        cd /usr/share/ansible/collections/ansible_collections/opensvc/$collection
        ansible-lint || ret=1
        echo "=> End of syntax linting for role $collection"
        echo
    done
    exit $ret
fi


if [ "$1" = 'ansible-test-sanity' ]; then
    for collection in $(cd /usr/share/ansible/collections/ansible_collections/opensvc && ls -1)
    do
        echo "=> Start ansible-test for collection opensvc/$collection"
	cd /usr/share/ansible/collections/ansible_collections/opensvc/$collection
        ansible-test sanity || ret=1
        echo "=> End of ansible-test for collection opensvc/$collection"
        echo
    done
    exit $ret
fi

exec "$@"

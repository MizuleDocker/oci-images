#!/bin/bash

# Default the TZ environment variable to UTC.
TZ=${TZ:-UTC}
export TZ

# Set environment variable that holds the Internal Docker IP
INTERNAL_IP=$(ip route get 1 | awk '{print $(NF-2);exit}')
export INTERNAL_IP

# The panel may run the server as a uid that has no passwd entry, and ssh refuses to start without one
# ("No user exists for uid"). Give that uid an entry through nss_wrapper.
if ! id -un > /dev/null 2>&1; then
    NSS_WRAPPER_LIB=$(find /usr/lib -name 'libnss_wrapper.so' 2> /dev/null | head -n 1)
    if [ -n "$NSS_WRAPPER_LIB" ]; then
        NSS_WRAPPER_PASSWD=$(mktemp)
        NSS_WRAPPER_GROUP=$(mktemp)
        cat /etc/passwd > "$NSS_WRAPPER_PASSWD"
        cat /etc/group > "$NSS_WRAPPER_GROUP"
        echo "container_$(id -u):x:$(id -u):$(id -g):container:${HOME:-/home/container}:/bin/bash" >> "$NSS_WRAPPER_PASSWD"
        echo "container_$(id -g):x:$(id -g):" >> "$NSS_WRAPPER_GROUP"
        export NSS_WRAPPER_PASSWD NSS_WRAPPER_GROUP LD_PRELOAD="$NSS_WRAPPER_LIB"
    fi
fi

# Switch to the container's working directory
cd /home/container || exit 1

for hook in /entrypoint.d/*.sh; do
    if [ -r "$hook" ]; then
        # shellcheck source=/dev/null
        . "$hook"
    fi
done

PARSED=$(echo "${STARTUP}" | sed -e 's/{{/${/g' -e 's/}}/}/g')

printf "\033[1m\033[33mcontainer@calagopus~ \033[0m%s\n" "$PARSED"

# Stay alive until the server has handled the stop signal
trap : HUP QUIT ABRT TERM
eval "$PARSED"

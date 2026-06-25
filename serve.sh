#!/bin/bash

__DIR__=$(dirname $(readlink -f $0))

ENV_FILE=.env
ENV_FILE_PATH="${__DIR__}/${ENV_FILE}"

if [[ -f "$ENV_FILE_PATH" ]]; then
    source "$ENV_FILE_PATH"
fi

HOST_TO_PROXY="${HOST_TO_PROXY:-$1}"

OLLAMA_PROXY_PORT="${OLLAMA_PROXY_PORT:-3000}"
OLLAMA_HOST="${OLLAMA_HOST:-http://localhost:11434}"
OLLAMA_HOST_FROM_FILE=

OLLAMA_PROXY_SCRIPT_FILE=ollama-proxy.js
OLLAMA_PROXY_SCRIPT_FILE_PATH="${__DIR__}/${OLLAMA_PROXY_SCRIPT_FILE}"


OLLAMA_HOST_FILE=ollama_host.txt
OLLAMA_HOST_FILE_PATH="${__DIR__}/${OLLAMA_HOST_FILE}"

if [[ -z "$HOST_TO_PROXY" ]]; then
    if [[ -v OLLAMA_HOST_FROM_FILE && -f $OLLAMA_HOST_FILE_PATH ]]; then
        OLLAMA_HOST_FROM_FILE=$(cat "${OLLAMA_HOST_FILE_PATH}"|head -n 1)
    fi
else
    OLLAMA_HOST=$HOST_TO_PROXY
fi

if [[ ! -z "$OLLAMA_HOST_FROM_FILE" && "$OLLAMA_HOST_FROM_FILE" != "" ]]; then
    OLLAMA_HOST=$OLLAMA_HOST_FROM_FILE
fi

echo "HOST_TO_PROXY=${HOST_TO_PROXY}"
echo "OLLAMA_HOST=${OLLAMA_HOST}"
echo "OLLAMA_HOST_FROM_FILE=${OLLAMA_HOST_FROM_FILE}"

current_process=$(netstat -tulpn|grep -i $OLLAMA_PROXY_PORT|grep LISTEN|grep '\/node'| awk '{print $7}');

if [[ ! -z "$current_process" ]]; then
    echo current_process $current_process

    current_process="${current_process/\/node/}"

    echo current_process repl $current_process

    kill -9 $current_process
fi

node "${OLLAMA_PROXY_SCRIPT_FILE_PATH}"

#!/bin/sh
rsync -av --delete -e 'ssh -o StrictHostKeyChecking=no -i "secrets/yandex-cloud"' \
  salt/ "terraform@84.252.133.160:/srv/salt/"

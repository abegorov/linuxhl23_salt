#!/bin/sh
rsync -av --delete -e 'ssh -o StrictHostKeyChecking=no -i "secrets/yandex-cloud"' \
  salt/ "terraform@158.160.230.46:/srv/salt/"

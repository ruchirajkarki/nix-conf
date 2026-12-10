#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
sed -i.bak -e 's/ubuntu-lastest/ubuntu-latest/' -e 's/needs: biuld/needs: build/' -e 's/github.sha }"/github.sha }}"/' .github/workflows/deploy.yml
rm -f .github/workflows/deploy.yml.bak
